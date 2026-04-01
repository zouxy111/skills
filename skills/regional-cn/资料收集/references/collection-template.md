# 资料包模板

## 默认目录

```text
资料主题/
  00_index.md
  01_sources.csv
  02_raw_html/
  03_clean_text/
  04_pdfs/
  05_images/
  06_screenshots/
  07_metadata/
```

## metadata JSON 示例

```json
{
  "id": "001",
  "title": "示例标题",
  "site": "example.com",
  "url": "https://example.com/article",
  "author": "",
  "published_at": "2026-03-19",
  "captured_at": "2026-03-19T10:00:00+08:00",
  "files": {
    "html": "02_raw_html/001_2026-03-19_example_article.html",
    "text": "03_clean_text/001_2026-03-19_example_article.txt",
    "screenshot": "06_screenshots/001_2026-03-19_example_article.png"
  },
  "notes": ""
}
```
