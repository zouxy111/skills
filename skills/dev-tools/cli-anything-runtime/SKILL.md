---
name: cli-anything-runtime
description: Use when a task needs real office-document automation or Mermaid diagram generation through installed CLI-Anything harnesses instead of pure text generation. This runtime skill is for consuming existing CLI-Anything commands, not for building new harnesses.
---

# CLI-Anything Runtime

Use this skill when the user needs **real software-backed output** for office documents or Mermaid diagrams.

Current local commands:

- `/Users/zouxingyu/.local/bin/cli-anything-libreoffice`
- `/Users/zouxingyu/.local/bin/cli-anything-mermaid`

Use CLI-Anything as an **execution layer**, not as a search, memory, or orchestration layer.

## When to use this skill

Use it for:

- high-fidelity document export or format conversion
- Writer / Calc / Impress project creation
- ODT / ODS / ODP / PDF / DOCX / XLSX / PPTX export workflows
- Mermaid diagram project creation
- Mermaid source management
- Mermaid SVG / PNG / share-link generation

## When NOT to use this skill

Do **not** use it for:

- web search
- memory retrieval or storage
- RAG / knowledge-base lookup
- lightweight markdown/docx/xlsx editing that existing native skills already handle well
- browser research flows
- building new CLI-Anything harnesses (use the official `cli-anything` builder skill for that)

## Command usage rules

1. Prefer `--help` first when the exact subcommand is unknown.
2. Prefer `--json` for agent consumption whenever a command supports it.
3. Use absolute command paths if PATH resolution is uncertain.
4. Treat LibreOffice as the **real export / conversion backend**.
5. Treat Mermaid as the **diagram generation / sharing backend**.

## LibreOffice patterns

### Inspect capabilities

```bash
/Users/zouxingyu/.local/bin/cli-anything-libreoffice --help
/Users/zouxingyu/.local/bin/cli-anything-libreoffice writer --help
/Users/zouxingyu/.local/bin/cli-anything-libreoffice export --help
```

### Machine-readable inspection

```bash
/Users/zouxingyu/.local/bin/cli-anything-libreoffice --json document info --project ./demo.lo-cli.json
```

### Typical workflow

```bash
/Users/zouxingyu/.local/bin/cli-anything-libreoffice document new --type writer -n "Report" -o ./report.lo-cli.json
/Users/zouxingyu/.local/bin/cli-anything-libreoffice --project ./report.lo-cli.json writer add-heading -t "Title" -l 1
/Users/zouxingyu/.local/bin/cli-anything-libreoffice --project ./report.lo-cli.json writer add-paragraph -t "Body text"
/Users/zouxingyu/.local/bin/cli-anything-libreoffice --project ./report.lo-cli.json export render ./report.odt -p odt --overwrite
```

Best use cases:

- convert structured content into real office files
- export research output to ODF/PDF
- create spreadsheet or presentation artifacts from structured data

## Mermaid patterns

### Inspect capabilities

```bash
/Users/zouxingyu/.local/bin/cli-anything-mermaid --help
/Users/zouxingyu/.local/bin/cli-anything-mermaid diagram --help
/Users/zouxingyu/.local/bin/cli-anything-mermaid export --help
```

### Typical workflow

```bash
/Users/zouxingyu/.local/bin/cli-anything-mermaid project new -o ./architecture.mermaid.json
/Users/zouxingyu/.local/bin/cli-anything-mermaid --project ./architecture.mermaid.json diagram set --code 'graph TD; A-->B;'
/Users/zouxingyu/.local/bin/cli-anything-mermaid --project ./architecture.mermaid.json export render --format svg --output ./architecture.svg
```

Best use cases:

- architecture diagrams
- workflow charts
- report visuals
- publishable SVG/PNG artifacts

## Local references

- LibreOffice source harness: `/Users/zouxingyu/.local/share/cli-anything/src/CLI-Anything/libreoffice/agent-harness`
- Mermaid source harness: `/Users/zouxingyu/.local/share/cli-anything/src/CLI-Anything/mermaid/agent-harness`
- LibreOffice packaged skill source: `/Users/zouxingyu/.local/share/cli-anything/src/CLI-Anything/libreoffice/agent-harness/cli_anything/libreoffice/skills/SKILL.md`

## Output expectations

When using this skill, report:

- which command was used
- which project/artifact paths were read or written
- which real output files were generated
- any backend limitation (for example missing export format or invalid diagram source)
