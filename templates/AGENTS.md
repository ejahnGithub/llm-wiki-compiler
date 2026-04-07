# Wiki Knowledge Base

You have access to a compiled knowledge wiki for this project. The wiki is a structured, interlinked collection of markdown files that synthesizes raw source documents into topic-based briefings.

## Wiki location

- **Wiki directory**: `wiki/`
- **Index**: `wiki/INDEX.md` — catalog of all wiki pages with summaries
- **Log**: `wiki/log.md` — chronological record of ingests, queries, and maintenance
- **Raw sources**: `raw/` — immutable source documents (articles, papers, notes)

## How to use the wiki

### Reading (default behavior)

When you need context on a topic:

1. Read `wiki/INDEX.md` to find relevant pages
2. Read the specific topic pages
3. One wiki article typically synthesizes 10-20 raw source files — prefer wiki pages over reading raw sources directly
4. Fall back to `raw/` only when wiki coverage is insufficient

### Ingest workflow

When the user adds a new source to `raw/` and asks you to ingest it:

1. Read the new source document
2. Discuss key takeaways with the user
3. Create or update a summary page in `wiki/`
4. Update `wiki/INDEX.md` with the new page
5. Update any related entity/concept pages that reference overlapping topics
6. Append an entry to `wiki/log.md` with format: `## [YYYY-MM-DD] ingest | Source Title`

A single source may touch 10-15 wiki pages. Update all affected pages.

### Query workflow

When the user asks a question:

1. Search `wiki/INDEX.md` for relevant pages
2. Read those pages and synthesize an answer
3. Cite wiki pages in your response
4. If the answer is valuable as a standalone reference, offer to file it as a new wiki page

### Lint workflow

When the user asks to health-check the wiki:

1. Look for contradictions between pages
2. Find stale claims superseded by newer sources
3. Identify orphan pages with no inbound links
4. Flag important concepts mentioned but lacking their own page
5. Suggest missing cross-references
6. Recommend new sources to investigate

## Rules

- **Never modify files in `raw/`** — raw sources are immutable
- **Wiki pages are your responsibility** — create, update, and cross-reference them
- **Always update `wiki/INDEX.md`** when adding or modifying wiki pages
- **Always append to `wiki/log.md`** after any ingest or maintenance operation
- **Use wikilinks** (`[[Page Name]]`) for cross-references between wiki pages
- **Use YAML frontmatter** on wiki pages with: `title`, `tags`, `sources`, `last_updated`
