# Helper library (Windows PowerShell 5.1+ twin of _jira.sh).
#
# Example:
#   . (Join-Path $PSScriptRoot '_jira.ps1')
#   $issue = Get-JiraIssueNumberFromString 'feature/ABC-123-test'
#   # ABC-123

# Returns the first Jira-style issue number (e.g. ABC-123, upper-cased) found in the
# string, or an empty string when there is none.
function Get-JiraIssueNumberFromString {
  param([string]$InputString)

  $m = [regex]::Match($InputString, '\b[A-Za-z]{2,}-[0-9]+\b')
  if (-not $m.Success) { return '' }
  return $m.Value.ToUpperInvariant()
}
