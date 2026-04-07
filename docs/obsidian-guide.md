# Using llm-wiki-compiler with Obsidian

> Your LLM writes the wiki. You just feed it sources and browse the results.

llm-wiki-compiler turns Copilot CLI into a personal research assistant that lives inside your Obsidian vault. You drop articles into `raw/`, talk to Copilot, and watch interlinked wiki pages appear in real-time — complete with Graph View connections.

---

## 1. Initialize in your Obsidian vault

```bash
cd ~/Documents/Obsidian\ Vault
~/workspace/llm-wiki-compiler/script/wiki-init --name "My Notes"
```

This creates:

| Path | Purpose |
|------|---------|
| `wiki/` | LLM-maintained knowledge pages (Obsidian sees these immediately) |
| `raw/` | Immutable source documents you feed in |
| `AGENTS.md` | Teaches Copilot CLI the wiki workflows automatically |
| `.github/hooks/` | Guardrails — protects `raw/` from edits, logs all wiki changes |
| `.wiki-compiler.json` | Config file (name, output dir, mode) |

Everything is plain markdown. Obsidian picks it all up with zero configuration.

## 2. Add a source

Drop any article or note into `raw/`. Three easy ways:

- **[Obsidian Web Clipper](https://obsidian.md/clipper)** — browser extension that saves articles as markdown directly into your vault. Point its output to `raw/`.
- **Manual copy** — `cp ~/Downloads/some-article.md raw/`
- **Write directly** — create a new note in Obsidian under `raw/`

Sources in `raw/` are immutable — the agent will never modify them.

## 3. Open Copilot CLI and ingest

```bash
cd ~/Documents/Obsidian\ Vault
copilot
```

Then say:

```
Ingest the new source in raw/some-article.md
```

Copilot reads `AGENTS.md`, understands the wiki workflow, and will:

1. **Read** the source document
2. **Create or update** wiki pages in `wiki/` — a single source may touch 10–15 pages
3. **Update** `wiki/INDEX.md` with new entries
4. **Append** to `wiki/log.md` with a timestamped record

The hooks silently enforce guardrails in the background: `raw/` stays read-only, and every wiki change is logged automatically.

## 4. Query your knowledge base

In the same Copilot session, ask anything:

```
What are the key themes across my sources?
```

```
Compare topic X vs topic Y
```

```
Health-check the wiki — find contradictions, orphan pages, missing cross-references
```

The agent searches `wiki/INDEX.md`, reads relevant pages, and synthesizes answers — citing its sources. If the answer is valuable as a standalone reference, it can file it as a new wiki page.

## 5. Browse in Obsidian

Keep Obsidian open alongside your terminal. As Copilot creates and updates pages:

- **File Explorer** — wiki pages appear in real-time under `wiki/`
- **Graph View** — see how topics connect via `[[wikilinks]]`
- **Search** — full-text search across all wiki pages and raw sources
- **Backlinks** — see which pages reference each other

---

## The key insight

You don't write the wiki. You just:

1. **Feed** sources into `raw/`
2. **Talk** to Copilot CLI
3. **Browse** the results in Obsidian

The agent handles all the summarizing, cross-referencing, and maintenance. Your wiki grows organically as you feed it more sources — and Obsidian gives you a rich visual interface to explore it.

---

## Tips

- **Batch ingest**: Drop multiple files into `raw/`, then say *"Ingest all new sources in raw/"*
- **Modes**: Use `--mode recommended` if you want the agent to prefer wiki content over raw sources (default is `staging` where wiki supplements your workflow)
- **Web Clipper workflow**: Set Obsidian Web Clipper's save directory to `raw/` — then clipping an article and saying "ingest" is a two-step loop
- **Git-friendly**: The whole vault works with git. Commit `wiki/` and `raw/` to track your knowledge base over time
