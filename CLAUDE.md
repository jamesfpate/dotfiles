# CLAUDE.md

Read `README.md` first, then the files it points to: they are the source of truth. Don't copy their contents into
this file; it goes stale.

Rules the files can't tell you:
- This repo is public: nothing confidential (no IBM account or project IDs, keys or internal URLs). Machine-specific
  values come from `chezmoi init` prompts, kept in `~/.config/chezmoi/chezmoi.toml`.
- Never commit; the user does all commits.
- Edit the chezmoi source in `home/`, never the files in `~` (`chezmoi apply` overwrites them). Check with
  `chezmoi diff` before applying.
