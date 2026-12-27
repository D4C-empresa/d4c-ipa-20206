# Domain Docs — Single Context

This project uses a **single-context** documentation layout.

- **`GLOSSARY.md`** at the repo root contains all domain terms and definitions.
- **`docs/adr/`** directory at the repo root contains Architecture Decision Records.

## Consumer Rules

- Read `GLOSSARY.md` first when encountering unknown domain terms.
- All ADRs live in `docs/adr/` and should follow the project's ADR template/convention.
- The glossary is the single source of truth for domain terminology; do not scatter definitions across multiple files.