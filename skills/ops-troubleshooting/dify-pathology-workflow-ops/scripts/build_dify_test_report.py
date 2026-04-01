#!/usr/bin/env python3
from __future__ import annotations
import argparse, json
from pathlib import Path
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment

DEFAULT_HEADERS = [
    'case_id','category','expectation','input_text','output_text',
    'workflow_run_id','status','error','passed','result_type','verification_method','note'
]


def load_payload(path: Path):
    data = json.loads(path.read_text())
    if isinstance(data, list):
        return {'summary': {}, 'selected_cases': data, 'observed_extra': []}
    if isinstance(data, dict):
        data.setdefault('summary', {})
        data.setdefault('selected_cases', [])
        data.setdefault('observed_extra', [])
        return data
    raise ValueError('Unsupported JSON payload')


def write_markdown(prefix: Path, payload: dict):
    selected = payload['selected_cases']
    extra = payload['observed_extra']
    summary = payload.get('summary', {})
    lines = []
    lines.append(f"# {prefix.name}")
    lines.append('')
    if summary:
        for k, v in summary.items():
            lines.append(f'- {k}: `{v}`')
        lines.append('')
    lines.append('## selected_cases')
    lines.append('')
    lines.append('| ' + ' | '.join(DEFAULT_HEADERS) + ' |')
    lines.append('|' + '|'.join(['---'] * len(DEFAULT_HEADERS)) + '|')
    for row in selected:
        vals = []
        for h in DEFAULT_HEADERS:
            val = row.get(h, '')
            if isinstance(val, bool):
                val = 'true' if val else 'false'
            vals.append(str(val).replace('\n', '<br>'))
        lines.append('| ' + ' | '.join(vals) + ' |')
    if extra:
        lines.append('')
        lines.append('## observed_extra')
        lines.append('')
        lines.append('| ' + ' | '.join(DEFAULT_HEADERS) + ' |')
        lines.append('|' + '|'.join(['---'] * len(DEFAULT_HEADERS)) + '|')
        for row in extra:
            vals = []
            for h in DEFAULT_HEADERS:
                val = row.get(h, '')
                if isinstance(val, bool):
                    val = 'true' if val else 'false'
                vals.append(str(val).replace('\n', '<br>'))
            lines.append('| ' + ' | '.join(vals) + ' |')
    (prefix.with_suffix('.md')).write_text('\n'.join(lines))


def style_sheet(ws, header_fill='D9EAF7'):
    for cell in ws[1]:
        cell.font = Font(bold=True)
        cell.fill = PatternFill('solid', fgColor=header_fill)
    widths = {'A':12,'B':16,'C':24,'D':42,'E':56,'F':40,'G':14,'H':22,'I':10,'J':12,'K':18,'L':24}
    for col, width in widths.items():
        ws.column_dimensions[col].width = width
    for row in ws.iter_rows():
        for cell in row:
            cell.alignment = Alignment(wrap_text=True, vertical='top')


def write_xlsx(prefix: Path, payload: dict):
    wb = Workbook()
    ws = wb.active
    ws.title = 'selected_30'
    ws.append(DEFAULT_HEADERS)
    for row in payload['selected_cases']:
        ws.append([row.get(h, '') for h in DEFAULT_HEADERS])
    style_sheet(ws, 'D9EAF7')
    for row in ws.iter_rows(min_row=2, max_col=len(DEFAULT_HEADERS)):
        row[8].fill = PatternFill('solid', fgColor='C6EFCE' if row[8].value else 'FFC7CE')

    if payload['observed_extra']:
        ws2 = wb.create_sheet('observed_extra')
        ws2.append(DEFAULT_HEADERS)
        for row in payload['observed_extra']:
            ws2.append([row.get(h, '') for h in DEFAULT_HEADERS])
        style_sheet(ws2, 'FCE4D6')

    summary = wb.create_sheet('summary')
    for k, v in payload.get('summary', {}).items():
        summary.append([k, v])
    summary.column_dimensions['A'].width = 24
    summary.column_dimensions['B'].width = 60
    for row in summary.iter_rows():
        for cell in row:
            cell.alignment = Alignment(wrap_text=True)
            if cell.column == 1:
                cell.font = Font(bold=True)

    wb.save(prefix.with_suffix('.xlsx'))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--input', required=True, help='JSON payload path')
    ap.add_argument('--output-prefix', required=True, help='Output path without suffix')
    args = ap.parse_args()

    input_path = Path(args.input)
    prefix = Path(args.output_prefix)
    payload = load_payload(input_path)
    prefix.parent.mkdir(parents=True, exist_ok=True)
    prefix.with_suffix('.json').write_text(json.dumps(payload, ensure_ascii=False, indent=2))
    write_markdown(prefix, payload)
    write_xlsx(prefix, payload)
    print(prefix.with_suffix('.json'))
    print(prefix.with_suffix('.md'))
    print(prefix.with_suffix('.xlsx'))


if __name__ == '__main__':
    main()
