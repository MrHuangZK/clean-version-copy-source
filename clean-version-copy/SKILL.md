---
name: clean-version-copy
description: Create a next-version project directory by copying only source files while excluding build artifacts, dependency folders, caches, archives, binaries, logs, and secrets. Use when the user says "创建下一版", "开新版本目录", "复制一个干净版本", or wants to preserve an original directory as read-only while continuing work in a new version folder.
---

# Clean Version Copy

Use this skill to create a clean next-version directory without copying heavy or unsafe files.

## Required Behavior

- Keep the source directory read-only.
- Create or replace only the requested target directory.
- Exclude generated artifacts, dependency folders, caches, archives, binaries, logs, and secret files.
- Never print, copy into examples, or expose real secrets.
- Prefer `-DryRun` before the real copy when the source or target is large.
- After copying, report the target path and the generated `VERSION_NOTES.md`.

## Script

Use the bundled script:

```powershell
powershell -ExecutionPolicy Bypass -File "<skill-dir>\scripts\create-next-version.ps1" `
  -SourcePath "<source-version-dir>" `
  -TargetPath "<target-version-dir>"
```

Preview only:

```powershell
powershell -ExecutionPolicy Bypass -File "<skill-dir>\scripts\create-next-version.ps1" `
  -SourcePath "<source-version-dir>" `
  -TargetPath "<target-version-dir>" `
  -DryRun
```

Replace an existing target:

```powershell
powershell -ExecutionPolicy Bypass -File "<skill-dir>\scripts\create-next-version.ps1" `
  -SourcePath "<source-version-dir>" `
  -TargetPath "<target-version-dir>" `
  -Force
```

## Default Exclusions

Directories:

- `.git`
- `.worktrees`
- `node_modules`
- `release`
- `dist`
- `build`
- `.electron-dist`
- `__pycache__`
- `.pytest_cache`
- `.venv`
- `venv`

Files:

- `.env`
- `.env.*`
- `*.zip`
- `*.exe`
- `*.msi`
- `*.log`
- `*.tmp`
- `*.bak`
- `*.pyc`
- `*.pyo`
- `*.key`
- `*.pem`
- `id_rsa`
- `id_ed25519`

## Workflow

1. Identify the source version directory and target version directory.
2. Run `-DryRun` first unless the user explicitly asks to execute directly.
3. If the target exists, ask before using `-Force` unless the user already approved replacement.
4. Run the copy.
5. Verify that the target exists and contains `VERSION_NOTES.md`.
6. Report copied target path and key exclusions.

## Naming Guidance

For versioned worktrees, keep the existing naming convention:

```text
doc-clean-stop-v70
doc-clean-stop-v71
doc-clean-stop-v72
```

For generic projects:

```text
project-v001
project-v002
project-v003
```
