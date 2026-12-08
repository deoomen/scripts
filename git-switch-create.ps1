<#
.SYNOPSIS
  Creates and switches to a new Git branch named <prefix>/<sanitized-name>.
  Windows PowerShell 5.1+ twin of git-switch-create.sh.

.DESCRIPTION
  The branch name is lower-cased, every run of non-alphanumeric characters becomes a
  single hyphen, and the final <prefix>/<name> is capped at 64 characters.

.EXAMPLE
  git-switch-create.ps1 feature "ABC-123 My new feature"   # -> feature/abc-123-my-new-feature
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0)][string]$Prefix,
  [Parameter(Position = 1)][string]$BranchName
)
$ErrorActionPreference = 'Stop'

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  [Console]::Error.WriteLine('Error: git command not found. Please install Git.')
  exit 1
}

if (-not $Prefix) { $Prefix = Read-Host "Please enter the prefix (e.g., 'feature')" }

if ($Prefix -notmatch '^[a-zA-Z0-9._-]+$') {
  [Console]::Error.WriteLine('Error: Invalid prefix. Only alphanumeric characters, dots, underscores, and hyphens are allowed.')
  exit 1
}

if (-not $BranchName) { $BranchName = Read-Host "Please enter the branch name (e.g., 'new-branch')" }

# Special characters -> hyphens, collapse hyphen runs, drop a trailing hyphen, lowercase.
$BranchName = $BranchName -creplace '[^a-zA-Z0-9]', '-'
$BranchName = $BranchName -creplace '-+', '-'
$BranchName = $BranchName -creplace '-$', ''
$BranchName = $BranchName.ToLowerInvariant()

$charLimit = 64
$fullName = "$Prefix/$BranchName"
if ($fullName.Length -gt $charLimit) { $fullName = $fullName.Substring(0, $charLimit) }

Write-Host "Creating and switching to branch: $fullName"
& git switch -c $fullName
exit $LASTEXITCODE
