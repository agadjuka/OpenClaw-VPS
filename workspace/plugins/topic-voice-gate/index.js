/**
 * Во всех сессиях Telegram «группа + топик форума» пропускает к агенту только голосовые (voice/audio в теле).
 * Обычный текст не вызывает модель: before_dispatch с handled: true без ответа.
 *
 * Сессия топика в OpenClaw: …telegram:group:<chatId>:topic:<topicId>…
 * Лички и группы без ветки форума не затрагиваем.
 *
 * Не полагаемся на event.channel (может быть пустым).
 * Признаки голоса — как в dispatch: [Audio…], <media:audio>.
 */
module.exports = function register(api) {
  /** Соответствует sessionKey любого forum-topic в Telegram-группе. */
  const TELEGRAM_GROUP_FORUM_TOPIC_SK = /telegram:group:[^:]+:topic:\d+/i;

  function resolveSessionKey(event, ctx) {
    return String(event?.sessionKey ?? ctx?.sessionKey ?? "").trim();
  }

  function isTelegramForumTopicSession(sessionKey) {
    return TELEGRAM_GROUP_FORUM_TOPIC_SK.test(sessionKey);
  }

  function bodyLooksLikeVoice(raw) {
    const b = String(raw ?? "");
    if (b.includes("<media:audio>")) return true;
    if (/\[Audio\b/i.test(b)) return true;
    return false;
  }

  api.on(
    "before_dispatch",
    async (event, ctx) => {
      const sk = resolveSessionKey(event, ctx);
      if (!isTelegramForumTopicSession(sk)) return;
      const body = event.body ?? event.content ?? "";
      if (bodyLooksLikeVoice(body)) return;
      api.logger?.debug?.(
        `[topic-voice-gate] skip non-voice (handled) sessionKey=${sk.slice(0, 96)}`
      );
      return { handled: true };
    },
    { priority: 500 }
  );
};
