# TOOLS.md - Local Notes

Skills define _how_ tools work. This file is for _your_ specifics — the stuff that's unique to your setup.

## What Goes Here

Things like:

- Camera names and locations
- SSH hosts and aliases
- Preferred voices for TTS
- Speaker/room names
- Device nicknames
- Anything environment-specific

## Examples

```markdown
### Cameras

- living-room → Main area, 180° wide angle
- front-door → Entrance, motion-triggered

### SSH

- home-server → 192.168.1.100, user: admin

### TTS

- Preferred voice: "Nova" (warm, slightly British)
- Default speaker: Kitchen HomePod
```

## Why Separate?

Skills are shared. Your setup is yours. Keeping them apart means you can update skills without losing your notes, and share skills without leaking your infrastructure.

---

## Удаление сообщений (Telegram)
- Для удаления используй скрипт: `./skills/telegram-topic-manager/scripts/delete_message.sh`.
- Аргументы: `<BOT_TOKEN> <CHAT_ID> <MESSAGE_ID>`.
- Токен берется из `~/.openclaw/openclaw.json` (поле `channels.telegram.botToken`).
- Если пользователь просит удалить сообщение, не спрашивай как — используй этот скрипт сразу. Ссылки вида `https://t.me/c/<CHAT_ID>/...` можно распарсить для получения аргументов.

Add whatever helps you do your job. This is your cheat sheet.
