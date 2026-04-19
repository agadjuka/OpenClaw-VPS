#!/bin/bash
# Archive daily memory logs older than 30 days to reduce RAG context noise.
ARCHIVE_DIR="../memory/archive"
mkdir -p "$ARCHIVE_DIR"

find ../memory -maxdepth 1 -name "????-??-??.md" -type f -mtime +30 -exec mv {} "$ARCHIVE_DIR/" \;

echo "Memory auto-archiving complete."
