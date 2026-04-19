# Memory

## Automation
- **Sync TODO**: The script `/root/.openclaw/workspace/sync_todo.js` runs as a persistent background process.
- **Frequency**: Triggered automatically on file save (via `fs.watch` node.js watcher).
- **Features**: Supports nested hierarchy (indented subtasks in `TODO.md` are converted to nested blocks in Notion).
- **Logs**: Output is logged to `/root/.openclaw/workspace/sync_todo.log`.
- **Logic**: It performs a full sync (clears and recreates page content) to ensure Notion reflects the exact hierarchy of `TODO.md`.
