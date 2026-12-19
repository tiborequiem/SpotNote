---
name: sequential-git-commits
description: >-
  Always stage, commit, and push changes sequentially in small, atomic, logical
  steps instead of bulk commits. Use before finishing any feature, UI overhaul,
  refactor, or multi-file change.
---

# Sequential Git Commits

Never bundle unrelated changes or a whole UI overhaul into a single bulk commit.

## Workflow

1. **Inspect state** with `git status` and `git diff --stat`.
2. **Group changes logically** into small, self-contained units—for example:
   - Dependencies / configuration (`pubspec.yaml`, `pubspec.lock`, `firebase.json`)
   - Data models & services (`lib/models/`, `lib/services/`)
   - Theme & shared styling (`lib/theme/`, `lib/main.dart`)
   - One commit per screen or widget change (`lib/screens/<screen>.dart`)
   - Tests & documentation
3. **Commit sequentially** (one logical unit at a time):
   - Stage only the files for that unit (`git add <paths>`).
   - Never use `git add -A` or `git add .` when multiple unrelated changes exist.
   - Use clear conventional commit messages: `feat:`, `fix:`, `style:`, `refactor:`, `chore:`, `docs:`.
4. **Push after committing** when a remote is configured (`git push`).
   - If no remote is configured, commit locally and ask the user for the remote URL.
5. **Verify** with `git status` and `git log --oneline -n 10`.
