[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$SourcePath,

  [Parameter(Mandatory = $true)]
  [string]$TargetPath,

  [string]$ExcludeFile,

  [switch]$DryRun,

  [switch]$Force
)

$ErrorActionPreference = 'Stop'

$DefaultExcludeDirs = @(
  '.git',
  '.worktrees',
  'node_modules',
  'release',
  'dist',
  'build',
  '.electron-dist',
  '__pycache__',
  '.pytest_cache',
  '.venv',
  'venv'
)

$DefaultExcludeFiles = @(
  '.env',
  '.env.*',
  '*.zip',
  '*.exe',
  '*.msi',
  '*.log',
  '*.tmp',
  '*.bak',
  '*.pyc',
  '*.pyo',
  '*.key',
  '*.pem',
  'id_rsa',
  'id_ed25519'
)

function Get-FullPath {
  param([string]$Path)
  $resolved = Resolve-Path -LiteralPath $Path -ErrorAction SilentlyContinue
  if ($resolved) {
    return [System.IO.Path]::GetFullPath($resolved.Path)
  }
  return [System.IO.Path]::GetFullPath($Path)
}

function Read-ExcludeRules {
  param([string]$Path)

  $dirs = New-Object System.Collections.Generic.List[string]
  $files = New-Object System.Collections.Generic.List[string]

  if (-not $Path) {
    return @{ Dirs = $dirs; Files = $files }
  }

  if (-not (Test-Path -LiteralPath $Path)) {
    throw "Exclude file not found: $Path"
  }

  foreach ($line in Get-Content -LiteralPath $Path) {
    $rule = $line.Trim()
    if (-not $rule -or $rule.StartsWith('#')) {
      continue
    }

    if ($rule.EndsWith('/') -or $rule.EndsWith('\')) {
      $dirs.Add($rule.TrimEnd('/', '\'))
      continue
    }

    if ($rule.Contains('*') -or [System.IO.Path]::GetExtension($rule)) {
      $files.Add($rule)
      continue
    }

    $dirs.Add($rule)
    $files.Add($rule)
  }

  return @{ Dirs = $dirs; Files = $files }
}

if (-not (Test-Path -LiteralPath $SourcePath)) {
  throw "Source path not found: $SourcePath"
}

$sourceFull = Get-FullPath $SourcePath
$targetFull = [System.IO.Path]::GetFullPath($TargetPath)

if ($sourceFull.TrimEnd('\') -ieq $targetFull.TrimEnd('\')) {
  throw 'SourcePath and TargetPath must be different.'
}

$sourceWithSlash = $sourceFull.TrimEnd('\') + '\'
if ($targetFull.StartsWith($sourceWithSlash, [System.StringComparison]::OrdinalIgnoreCase)) {
  throw 'TargetPath cannot be inside SourcePath. This prevents recursive copies.'
}

$customRules = Read-ExcludeRules $ExcludeFile
$excludeDirs = @($DefaultExcludeDirs + $customRules.Dirs.ToArray()) | Sort-Object -Unique
$excludeFiles = @($DefaultExcludeFiles + $customRules.Files.ToArray()) | Sort-Object -Unique

Write-Output "Source: $sourceFull"
Write-Output "Target: $targetFull"
Write-Output "Mode: $(@{ $true = 'DryRun'; $false = 'Copy' }[$DryRun.IsPresent])"
Write-Output "Excluded directories: $($excludeDirs -join ', ')"
Write-Output "Excluded files: $($excludeFiles -join ', ')"

if ($DryRun) {
  Write-Output 'DryRun complete. No files were copied.'
  exit 0
}

if (Test-Path -LiteralPath $targetFull) {
  if (-not $Force) {
    throw "TargetPath already exists. Use -Force to replace it: $targetFull"
  }
  Remove-Item -LiteralPath $targetFull -Recurse -Force
}

New-Item -ItemType Directory -Path $targetFull | Out-Null

$robocopyArgs = @(
  $sourceFull,
  $targetFull,
  '/E',
  '/R:1',
  '/W:1',
  '/NFL',
  '/NDL',
  '/NP'
)

if ($excludeDirs.Count -gt 0) {
  $robocopyArgs += '/XD'
  $robocopyArgs += $excludeDirs
}

if ($excludeFiles.Count -gt 0) {
  $robocopyArgs += '/XF'
  $robocopyArgs += $excludeFiles
}

& robocopy @robocopyArgs | Out-Host
$robocopyExitCode = $LASTEXITCODE
if ($robocopyExitCode -gt 7) {
  throw "Robocopy failed with exit code $robocopyExitCode"
}

$notesPath = Join-Path $targetFull 'VERSION_NOTES.md'
$notes = @(
  '# Version Copy Notes',
  '',
  "| Field | Value |",
  "| --- | --- |",
  "| Created At | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') |",
  "| Source Path | $sourceFull |",
  "| Target Path | $targetFull |",
  '',
  '## Excluded Directories',
  '',
  ($excludeDirs | ForEach-Object { "- ``$($_)``" }),
  '',
  '## Excluded Files',
  '',
  ($excludeFiles | ForEach-Object { "- ``$($_)``" })
)

Set-Content -LiteralPath $notesPath -Value $notes -Encoding UTF8
Write-Output "Copy complete. Notes written to: $notesPath"
