<#
.SYNOPSIS
  Creates a GitHub draft pull request assigned to you, with a structured body.
  Windows PowerShell 5.1+ twin of git-pr-create.sh. Requires git and GitHub CLI (gh).

.DESCRIPTION
  git-pr-create.ps1 <pl|en> <target-branch> <title> [body] [jira-company]

  The body starts with "## Opis:" (pl) or "## Description:" (en). When jira-company is
  given, the Jira issue key is taken from the current branch name, prepended to the
  title, and a "## Jira:" link section is appended.

.EXAMPLE
  git-pr-create.ps1 en main "Add login page"
.EXAMPLE
  git-pr-create.ps1 en main "Add login page" "Implements the login form" mycompany
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0)][string]$Language,
  [Parameter(Position = 1)][string]$TargetBranch,
  [Parameter(Position = 2)][string]$PullRequestTitle,
  [Parameter(Position = 3)][string]$PullRequestBody = '_TODO_',
  [Parameter(Position = 4)][string]$JiraCompany
)
$ErrorActionPreference = 'Stop'

function Fail([string]$Message) { [Console]::Error.WriteLine($Message); exit 1 }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Fail 'Error: git command not found. Please install Git.' }
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { Fail 'Error: gh command not found. Please install GitHub CLI.' }

. (Join-Path $PSScriptRoot '_jira.ps1')

switch ($Language) {
  'pl' { $bodyHeader = '## Opis:' }
  'en' { $bodyHeader = '## Description:' }
  default { Fail "Error: first argument must be 'pl' or 'en'." }
}

if (-not $PullRequestTitle) { Fail 'Error: pull request title (3rd argument) is required.' }
if (-not $TargetBranch) { $TargetBranch = Read-Host "Please enter the target branch name (e.g., 'master')" }

$currentBranch = (& git rev-parse --abbrev-ref HEAD | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or -not $currentBranch) { Fail 'Error: could not determine the current branch.' }

$jiraIssueNumber = ''
$jiraSection = ''
if ($JiraCompany) {
  $jiraIssueNumber = Get-JiraIssueNumberFromString $currentBranch
  if (-not $jiraIssueNumber) {
    $jiraIssueNumber = Read-Host 'Could not find Jira issue number in branch name. Please enter the Jira issue number'
  }
  $jiraIssueUrl = "https://$JiraCompany.atlassian.net/browse/$jiraIssueNumber"
  $jiraSection = "`n`n## Jira:`n$jiraIssueUrl"
}

$prTitle = $PullRequestTitle
if ($jiraIssueNumber) { $prTitle = "$jiraIssueNumber $PullRequestTitle" }

# Windows PowerShell 5.1 drops embedded double quotes when passing arguments to native
# commands; escape them for the child's command-line parser (PowerShell 7.3+ does it itself).
if ($PSVersionTable.PSVersion.Major -lt 7) { $prTitle = $prTitle.Replace('"', '\"') }

# Body goes through a UTF-8 file: keeps newlines and non-ASCII (Polish) text intact.
$bodyText = "$bodyHeader`n$PullRequestBody$jiraSection"
$bodyFile = [IO.Path]::GetTempFileName()
try {
  [IO.File]::WriteAllText($bodyFile, $bodyText, (New-Object System.Text.UTF8Encoding($false)))
  & gh pr create --title $prTitle --body-file $bodyFile --base $TargetBranch --head $currentBranch --draft --assignee '@me'
  $code = $LASTEXITCODE
}
finally {
  Remove-Item -LiteralPath $bodyFile -Force -ErrorAction SilentlyContinue
}
exit $code
