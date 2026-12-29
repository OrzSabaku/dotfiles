---
name: chezmoi-dotfiles
description: >-
  Safely edit, preview, test, and apply home configuration files managed by
  chezmoi in this dotfiles repository. Use when changing files under ~/.config,
  shell startup files, mise configuration, or AI agent settings so edits go
  through the chezmoi source state instead of modifying deployed targets directly.
---

# Chezmoi Dotfiles Workflow

Edit the chezmoi source state rather than deployed destination files, preview
every change, and run repository checks before applying.

## Steps

1. **Locate the source file**:
   Run `chezmoi source-path <target>` (or inspect `chezmoi cd`) before editing.
   - Regular files can be edited in source or re-imported with `chezmoi re-add <target>`.
   - OS-specific templates under `home/.chezmoitemplates/` and `modify_`
     templates (such as Codex, Claude Code, Amp, Pi, and Discord settings) must
     be edited in source directly rather than via `chezmoi re-add`.
   - Encrypted private files (`~/.config/git/config.private`, `~/.config/npm/npmrc`)
     must be edited with `chezmoi edit <target>`.

2. **Preview changes safely**:
   ```sh
   chezmoi diff
   chezmoi apply --dry-run --verbose
   ```
   Never use `--force` to overwrite local changes blindly; resolve conflicts by
   inspecting the diff first.

3. **Run repository verification**:
   From the chezmoi source root (`chezmoi cd` or `git rev-parse --show-toplevel`):
   ```sh
   bundle exec rake test
   git diff --check
   ```

4. **Apply and verify**:
   ```sh
   chezmoi apply
   chezmoi verify
   ```
