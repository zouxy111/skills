#!/usr/bin/env python3
import argparse
import csv
import datetime as dt
import hashlib
import html
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path
from urllib.parse import urlparse
from urllib.request import Request, urlopen

UA = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36'


def slugify(s: str, max_len: int = 60) -> str:
    s = re.sub(r'\s+', '-', s.strip().lower())
    s = re.sub(r'[^a-z0-9\-\u4e00-\u9fff]+', '-', s)
    s = re.sub(r'-+', '-', s).strip('-')
    return s[:max_len] or 'item'


def normalize_url(url: str) -> str:
    return url.strip()


def fetch_url(url: str, timeout: int = 25):
    req = Request(url, headers={'User-Agent': UA, 'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8'})
    with urlopen(req, timeout=timeout) as resp:
        content_type = resp.headers.get('Content-Type', '')
        data = resp.read()
        final_url = resp.geturl()
        return final_url, content_type, data


def html_to_text(raw_html: str) -> str:
    try:
        from bs4 import BeautifulSoup  # type: ignore
        soup = BeautifulSoup(raw_html, 'html.parser')
        for tag in soup(['script', 'style', 'noscript']):
            tag.extract()
        text = soup.get_text('\n')
    except Exception:
        text = re.sub(r'<script[\s\S]*?</script>', ' ', raw_html, flags=re.I)
        text = re.sub(r'<style[\s\S]*?</style>', ' ', text, flags=re.I)
        text = re.sub(r'<[^>]+>', ' ', text)
        text = html.unescape(text)
    lines = [re.sub(r'\s+', ' ', x).strip() for x in text.splitlines()]
    return '\n'.join(x for x in lines if x)


def extract_title(raw_html: str, url: str) -> str:
    m = re.search(r'<title[^>]*>(.*?)</title>', raw_html, flags=re.I | re.S)
    if m:
        title = re.sub(r'\s+', ' ', html.unescape(m.group(1))).strip()
        if title:
            return title
    return url


def search_query(query: str, provider: str, limit: int):
    if provider == 'brave':
        tool = 'Brave-Search.brave_web_search'
        args = {'query': query, 'count': limit}
    else:
        tool = 'MiniMax.web_search'
        args = {'query': query}
    cmd = ['mcporter', 'call', tool, '--args', json.dumps(args, ensure_ascii=False), '--output', 'json']
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=40)
    if p.returncode != 0:
        raise RuntimeError(p.stderr or p.stdout)
    text = p.stdout
    urls = []
    for match in re.finditer(r'URL:\s*(https?://\S+)', text):
        u = match.group(1).strip()
        if u not in urls:
            urls.append(u)
        if len(urls) >= limit:
            break
    return urls


def ensure_dirs(base: Path):
    for name in ['02_raw_html', '03_clean_text', '04_pdfs', '05_images', '06_screenshots', '07_metadata']:
        (base / name).mkdir(parents=True, exist_ok=True)


def write_text(path: Path, data: str):
    path.write_text(data, encoding='utf-8')


def write_bytes(path: Path, data: bytes):
    path.write_bytes(data)


def dedupe_preserve(urls):
    seen = set()
    out = []
    for u in urls:
        nu = normalize_url(u)
        if nu and nu not in seen:
            seen.add(nu)
            out.append(nu)
    return out


def collect_one(idx: int, url: str, outdir: Path):
    captured_at = dt.datetime.now(dt.timezone(dt.timedelta(hours=8))).isoformat()
    final_url, content_type, data = fetch_url(url)
    site = (urlparse(final_url).netloc or 'site').replace(':', '_')
    date_part = dt.datetime.now().strftime('%Y-%m-%d')
    short = slugify(Path(urlparse(final_url).path).stem or site)
    prefix = f'{idx:03d}_{date_part}_{slugify(site, 25)}_{short}'
    meta = {
        'id': f'{idx:03d}',
        'url': url,
        'final_url': final_url,
        'site': site,
        'captured_at': captured_at,
        'content_type': content_type,
        'status': 'ok',
        'files': {},
    }
    title = final_url
    if 'pdf' in content_type.lower() or final_url.lower().endswith('.pdf'):
        pdf_path = outdir / '04_pdfs' / f'{prefix}.pdf'
        write_bytes(pdf_path, data)
        title = pdf_path.stem
        meta['files']['pdf'] = str(pdf_path.relative_to(outdir))
        text_path = None
    else:
        raw_html = data.decode('utf-8', errors='ignore')
        title = extract_title(raw_html, final_url)
        html_path = outdir / '02_raw_html' / f'{prefix}.html'
        text_path = outdir / '03_clean_text' / f'{prefix}.txt'
        write_text(html_path, raw_html)
        write_text(text_path, html_to_text(raw_html))
        meta['files']['html'] = str(html_path.relative_to(outdir))
        meta['files']['text'] = str(text_path.relative_to(outdir))
    meta['title'] = title
    meta['hash'] = hashlib.sha256(data).hexdigest()
    meta_path = outdir / '07_metadata' / f'{prefix}.json'
    write_text(meta_path, json.dumps(meta, ensure_ascii=False, indent=2))
    meta['files']['metadata'] = str(meta_path.relative_to(outdir))
    return {
        'id': f'{idx:03d}',
        'title': title,
        'site': site,
        'url': final_url,
        'author': '',
        'published_at': '',
        'captured_at': captured_at,
        'file_text': meta['files'].get('text', ''),
        'file_html': meta['files'].get('html', ''),
        'file_pdf': meta['files'].get('pdf', ''),
        'file_screenshot': '',
        'file_metadata': meta['files'].get('metadata', ''),
        'notes': '',
    }


def main():
    ap = argparse.ArgumentParser(description='Collect raw-source materials into a structured package.')
    ap.add_argument('--topic', required=True)
    ap.add_argument('--outdir', default='.')
    ap.add_argument('--url', action='append', default=[])
    ap.add_argument('--url-file')
    ap.add_argument('--query')
    ap.add_argument('--search-provider', choices=['brave', 'minimax'], default='brave')
    ap.add_argument('--limit', type=int, default=8)
    args = ap.parse_args()

    base = Path(args.outdir).expanduser().resolve() / slugify(args.topic, 80)
    base.mkdir(parents=True, exist_ok=True)
    ensure_dirs(base)

    urls = list(args.url)
    if args.url_file:
        urls += [line.strip() for line in Path(args.url_file).read_text(encoding='utf-8').splitlines() if line.strip()]
    if args.query:
        urls += search_query(args.query, args.search_provider, args.limit)
    urls = dedupe_preserve(urls)
    if not urls:
        print('No URLs to collect.', file=sys.stderr)
        return 2

    rows = []
    failures = []
    for i, url in enumerate(urls, 1):
        try:
            rows.append(collect_one(i, url, base))
            time.sleep(1.2)
        except Exception as e:
            failures.append({'url': url, 'error': str(e)})

    csv_path = base / '01_sources.csv'
    with csv_path.open('w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=['id','title','site','url','author','published_at','captured_at','file_text','file_html','file_pdf','file_screenshot','file_metadata','notes'])
        writer.writeheader()
        writer.writerows(rows)

    idx = [f'# 资料索引：{args.topic}', '', '## 采集概况', f'- 主题：{args.topic}', f'- 采集时间：{dt.datetime.now().isoformat()}', f'- 成功条数：{len(rows)}', f'- 失败条数：{len(failures)}', '']
    idx.append('## 条目列表')
    for row in rows:
        idx += [f"### {row['id']} {row['title']}", f"- 来源：{row['site']}", f"- URL：{row['url']}", f"- 抓取时间：{row['captured_at']}", f"- 文件：{row['file_text'] or row['file_pdf'] or row['file_html']}", '']
    if failures:
        idx += ['## 失败项']
        for item in failures:
            idx += [f"- {item['url']} :: {item['error']}"]
    (base / '00_index.md').write_text('\n'.join(idx), encoding='utf-8')

    summary = {'topic': args.topic, 'output_dir': str(base), 'success': len(rows), 'failed': len(failures)}
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0 if rows else 1

if __name__ == '__main__':
    raise SystemExit(main())
