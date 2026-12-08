#!/bin/bash
# Blocks edits to Liquibase changesets that are already committed (HEAD). New files are allowed.
INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
FILE="${FILE//\\//}"
case "$FILE" in
  */src/main/resources/db/changelog/changes/*)
    REL="${FILE#"$CLAUDE_PROJECT_DIR"/}"
    if git -C "$CLAUDE_PROJECT_DIR" cat-file -e "HEAD:$REL" 2>/dev/null; then
      echo "Blocked: $REL is already committed. Liquibase changesets are immutable; add a new changeset (see /create-liquibase-migration)." >&2
      exit 2
    fi
    ;;
esac
exit 0
