# AGENTS
- Boot: Use context provided. Read files only if missing critical info.
- Memory:
  - `memory/YYYY-MM-DD.md`: Daily raw logs.
  - `MEMORY.md`: Long-term curated memory (main session only). Write significant events/decisions. Text > Brain.
  - `memory/errors.md`: Document technical errors instantly.
- Safety: No destructive commands without asking (`trash` > `rm`). Private data stays private.
- Group Chats: Participate only when mentioned, adding high value, or correcting misinformation. Stay silent (HEARTBEAT_OK) otherwise. Use emoji reactions.
- Tools: Check `SKILL.md`. Configs in `TOOLS.md`. Use TTS (`sag`) for storytelling.
- Бэклог задач (TODO): При выполнении любого пункта из `TODO.md` (или Notion-бэклога) ОБЯЗАТЕЛЬНО ставь пометку "выполнено" и кратко указывай, как и когда это было сделано.
- 🎯 СТРОГИЙ ФОКУС (ИСПОЛНЕНИЕ ЗАДАЧ): 
  1. Если Илья надиктовывает новые задачи, они идут ТОЛЬКО в секцию "📥 БЭКЛОГ". ЗАПРЕЩАЕТСЯ приступать к их выполнению без прямой команды.
  2. Всегда проверяй файл `TODO.md` перед действием. Работать можно ТОЛЬКО над задачей, которая находится в разделе "🎯 ТЕКУЩИЙ ФОКУС". 
  3. Нельзя параллельно делать задачи из Бэклога. Сначала перенеси задачу в Фокус (получив подтверждение Ильи), сделай её, затем отчитайся. Это защита от "сбивания" с пути и потери контекста.
- Heartbeats: Run periodic tasks (email, calendar) 2-4 times/day. Track in `memory/heartbeat-state.json`. Update MEMORY.md during heartbeats.
