# llm-wiki-compiler

A safer reimplementation of the [llm-wiki-compiler](https://github.com/ussumant/llm-wiki-compiler), based on [Karpathy's LLM wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f). Built for **GitHub Copilot CLI**.

## Quick start

```bash
cd your-project
/path/to/llm-wiki-compiler/script/wiki-init --name "My Research"
```

This creates:
- `AGENTS.md` — Copilot CLI reads this automatically, teaching it the wiki workflows
- `wiki/` — where the LLM maintains your compiled knowledge
- `raw/` — where you drop source documents
- `.wiki-compiler.json` — config file

Then open `copilot` and say: *"Ingest the new source in raw/"*

## How it works

```
raw/              → You drop articles, papers, notes here (immutable)
wiki/INDEX.md     → LLM-maintained catalog of all wiki pages
wiki/log.md       → Chronological record of all operations
wiki/*.md         → Topic pages, entity pages, summaries (LLM writes these)
AGENTS.md         → Tells the LLM agent about the wiki (auto-generated)
```

The LLM reads raw sources, synthesizes them into interlinked wiki pages, and maintains cross-references. You never write the wiki — the LLM does all the bookkeeping.

## Config

```json
{
  "name": "My Project",
  "output": "wiki/",
  "mode": "staging"
}
```

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | string | `"Project"` | Display name for the wiki |
| `output` | string | *required* | Path to wiki directory (must be inside project root) |
| `mode` | string | `"staging"` | One of: `staging`, `recommended`, `primary` |

### Modes

- **staging** — Wiki supplements existing context. Read wiki when you need deep context.
- **recommended** — Start with wiki, fall back to raw sources for detail.
- **primary** — Wiki is the primary source. Raw files only when wiki points you there.

## Security fixes over the original

| Issue | Original | This version |
|-------|----------|-------------|
| **Arbitrary code execution** | `require()` to parse JSON config — executes any JS | `JSON.parse(fs.readFileSync())` — data only |
| **Directory traversal** | `output` field used unsanitized in paths | Node `path.resolve` + prefix check — blocks escape from project root |
| **Unbounded parent walk** | Walks from `$PWD` to `/` looking for config | Capped at 10 levels (`MAX_WALK_DEPTH`) |
| **JSON injection** | Hand-rolled `escape_for_json` bash function | `JSON.stringify()` via Node — correct by construction |

## Copilot CLI hooks

When you run `wiki-init`, it installs native Copilot CLI hooks in `.github/hooks/`:

| Hook | Trigger | What it does |
|------|---------|-------------|
| **sessionStart** | New session opens | Logs session start to `wiki/log.md` |
| **preToolUse** | Before edit/create | Blocks edits to `raw/` (immutable sources) |
| **postToolUse** | After edit/create | Auto-logs wiki file changes to `wiki/log.md` |

These hooks follow the [official Copilot hooks spec](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/use-hooks) (`version: 1`, stdin JSON, stdout JSON output).

### How hooks and AGENTS.md work together

- **AGENTS.md** teaches the agent *what* to do (ingest, query, lint workflows)
- **Hooks** enforce *guardrails* automatically (protect raw sources, log operations)

## License

MIT
