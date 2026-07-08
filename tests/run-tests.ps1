param(
  [string]$ScriptPath = (Join-Path $PSScriptRoot '..\create-next-version.ps1')
)

$ErrorActionPreference = 'Stop'

function Assert-True {
  param(
    [bool]$Condition,
    [string]$Message
  )
  if (-not $Condition) {
    throw $Message
  }
}

$sandbox = Join-Path ([System.IO.Path]::GetTempPath()) ('clean-version-copy-test-' + [guid]::NewGuid().ToString('N'))
$source = Join-Path $sandbox 'source'
$target = Join-Path $sandbox 'target'
$dryRunTarget = Join-Path $sandbox 'dry-run-target'

try {
  New-Item -ItemType Directory -Path $source | Out-Null
  New-Item -ItemType Directory -Path (Join-Path $source 'src') | Out-Null
  New-Item -ItemType Directory -Path (Join-Path $source 'node_modules') | Out-Null
  New-Item -ItemType Directory -Path (Join-Path $source 'release') | Out-Null
  New-Item -ItemType Directory -Path (Join-Path $source '__pycache__') | Out-Null

  Set-Content -LiteralPath (Join-Path $source 'src\app.txt') -Value 'source code' -Encoding UTF8
  Set-Content -LiteralPath (Join-Path $source 'node_modules\large.txt') -Value 'dependency' -Encoding UTF8
  Set-Content -LiteralPath (Join-Path $source 'release\app.zip') -Value 'artifact' -Encoding UTF8
  Set-Content -LiteralPath (Join-Path $source '__pycache__\cache.pyc') -Value 'cache' -Encoding UTF8
  Set-Content -LiteralPath (Join-Path $source '.env') -Value 'SECRET=real-value' -Encoding UTF8
  Set-Content -LiteralPath (Join-Path $source 'debug.log') -Value 'log' -Encoding UTF8
  Set-Content -LiteralPath (Join-Path $source 'README.md') -Value 'readme' -Encoding UTF8

  & $ScriptPath -SourcePath $source -TargetPath $dryRunTarget -DryRun | Out-Null
  Assert-True (-not (Test-Path -LiteralPath $dryRunTarget)) 'DryRun should not create target directory.'

  & $ScriptPath -SourcePath $source -TargetPath $target | Out-Null
  Assert-True (Test-Path -LiteralPath (Join-Path $target 'src\app.txt')) 'Source file was not copied.'
  Assert-True (Test-Path -LiteralPath (Join-Path $target 'README.md')) 'README was not copied.'
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $target 'node_modules'))) 'node_modules should be excluded.'
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $target 'release'))) 'release should be excluded.'
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $target '__pycache__'))) '__pycache__ should be excluded.'
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $target '.env'))) '.env should be excluded.'
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $target 'debug.log'))) '*.log should be excluded.'
  Assert-True (Test-Path -LiteralPath (Join-Path $target 'VERSION_NOTES.md')) 'VERSION_NOTES.md should be generated.'

  Write-Output 'All tests passed.'
}
finally {
  if (Test-Path -LiteralPath $sandbox) {
    Remove-Item -LiteralPath $sandbox -Recurse -Force
  }
}
