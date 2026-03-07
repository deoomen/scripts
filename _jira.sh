#!/bin/bash

# Example:
# jira_issue_number=$(extract_jira_issue_number_from_string "feature/ABC-123-test")
# ABC-123
extract_jira_issue_number_from_string() {
  local input="$1"
  local issue_number=$(echo "$input" | grep -o '\b[A-Za-z]\{2,\}-[0-9]\+\b')

  if [ -z "$issue_number" ]; then
    echo ""
  else
    issue_number=$(echo "$issue_number" | tr '[:lower:]' '[:upper:]')

    echo "$issue_number"
  fi
}
