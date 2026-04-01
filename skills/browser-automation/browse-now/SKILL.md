---
name: browse-now
description: Browser automation CLI that controls the user's actual browser with their login sessions. Use when needing to access authenticated websites, fill forms, interact with dynamic pages, or extract content that web_search cannot reach. Do not use for simple public page lookups.
---

# browse-now — Browser Automation CLI

You have `browse-now` on your PATH. It controls the user's actual browser with their login sessions — use it for authenticated sites, form filling, and dynamic content that web_search can't reach.

**Don't use** for public pages that web_search can answer.

**Core loop**: open → snapshot → interact → snapshot again.
```
browse-now open <url>              # Open page
browse-now snapshot -i             # Get interactive elements (@e1, @e2...)
browse-now click @e5               # Click by ref
browse-now fill @e3 "text"         # Fill input by ref
browse-now get page-text           # Read page content
```

Refs reset after navigation — always re-snapshot. Verify with `browse-now get url`.

Run `browse-now --help` and `browse-now <command> --help` for all options (find, screenshot, scroll, type, press, etc.).
