# Usage Guide

## Basic copy

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "D:\demo\project-v1" `
  -TargetPath "D:\demo\project-v2"
```

## Preview before copying

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "D:\demo\project-v1" `
  -TargetPath "D:\demo\project-v2" `
  -DryRun
```

`-DryRun` only prints the planned source, target and exclude rules. It does not create the target directory.

## Replace an existing target

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "D:\demo\project-v1" `
  -TargetPath "D:\demo\project-v2" `
  -Force
```

`-Force` deletes the existing target directory before copying. The script refuses to copy into the source directory itself or any subdirectory under the source path.

## Add custom exclude rules

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "D:\demo\project-v1" `
  -TargetPath "D:\demo\project-v2" `
  -ExcludeFile ".\examples\exclude.example.txt"
```

## Recommended workflow

1. Run `-DryRun`.
2. Check the printed exclude rules.
3. Run the real copy.
4. Open `VERSION_NOTES.md` in the target directory.
5. Build or install dependencies only inside the new version directory when needed.

