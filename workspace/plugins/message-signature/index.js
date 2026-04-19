/**
 * Префикс исходящих сообщений: 🟢 Lite / 🟡 Pro по id модели и имя агента.
 *
 * В message_sending OpenClaw не передаёт model в metadata. Кэшируем из llm_output.
 * Важно: Telegram chatId часто number — везде приводим к строке для ключей Map.
 */
const fs = require("fs");
const path = require("path");

const REGISTRY_PATH = path.join(
  process.env.HOME || "",
  ".openclaw/workspace/agents_registry.json"
);

function normId(value) {
  if (value === undefined || value === null) return "";
  return String(value).trim();
}

function loadAgentRegistry() {
  try {
    if (fs.existsSync(REGISTRY_PATH)) {
      return JSON.parse(fs.readFileSync(REGISTRY_PATH, "utf8"));
    }
  } catch (e) {
    /* ignore */
  }
  return {};
}

function resolveAgentFromConfig(api, agentId) {
  if (!agentId || !api?.config?.agents?.list) return null;
  const list = api.config.agents.list;
  if (!Array.isArray(list)) return null;
  const entry = list.find((a) => a && a.id === agentId);
  if (!entry) return null;
  const name = entry.identity?.name || entry.name || agentId;
  const emoji = entry.identity?.emoji || entry.emoji || "";
  return { name, emoji: emoji ? `${emoji} ` : "" };
}

function resolveAgentLabel(api, agentId) {
  const reg = loadAgentRegistry();
  if (agentId && reg[agentId]) {
    const { name, emoji } = reg[agentId];
    const em = emoji ? `${emoji} ` : "";
    return `${em}${name || agentId}`;
  }
  const fromCfg = resolveAgentFromConfig(api, agentId);
  if (fromCfg) return `${fromCfg.emoji}${fromCfg.name}`;
  return agentId || "Agent";
}

function modelTierIcon(model) {
  const m = (model || "").toLowerCase();
  if (m.includes("pro")) return "🟡";
  return "🟢";
}

/**
 * Убирает типичные служебные префиксы у ответа Заметчика (модель часто игнорирует текстовые правила).
 * Срабатывает только для agentId note_taker.
 */
function stripNoteTakerServicePrefix(text) {
  if (typeof text !== "string" || !text) return text;
  let t = text.replace(/^\uFEFF/, "").trim();
  const chunk = new RegExp(
    "^(?:\\s*(?:Записала|Записал|Записано|Записываю|" +
      "Добавляю\\s*заметку|Сохраняю|Готово\\.?|Понял\\.?|Ок\\.?|Окей)\\s*[.:;—\\-–]?\\s*)+",
    "i"
  );
  let prev;
  do {
    prev = t;
    t = t.replace(chunk, "");
  } while (t !== prev);
  return t.trim();
}

module.exports = function register(api) {
  /** sessionKey → chat id (нормализованная строка) */
  const sessionToConversation = new Map();
  /** chat id → { model, agentId, ts } */
  const conversationLastMeta = new Map();
  /** sessionKey → последняя мета с llm_output (запасной поиск по сессии) */
  const sessionLastMeta = new Map();

  function bindSessionToConversation(sessionKey, conversationId) {
    const sk = typeof sessionKey === "string" ? sessionKey.trim() : "";
    const cid = normId(conversationId);
    if (!sk || !cid) return;
    sessionToConversation.set(sk, cid);
  }

  api.on("before_dispatch", (_event, ctx) => {
    bindSessionToConversation(ctx.sessionKey, ctx.conversationId);
  });

  api.on("reply_dispatch", (event) => {
    bindSessionToConversation(event.sessionKey, event.originatingTo);
  });

  api.on("subagent_spawned", (event) => {
    bindSessionToConversation(event.childSessionKey, event.requester?.to);
  });

  api.on("llm_output", (event, ctx) => {
    const sk = ctx.sessionKey;
    const model = event.model;
    if (typeof sk !== "string" || !sk || typeof model !== "string" || !model) return;

    const row = {
      model,
      agentId: ctx.agentId,
      ts: Date.now(),
    };
    sessionLastMeta.set(sk, row);

    const conv = sessionToConversation.get(sk);
    if (conv) conversationLastMeta.set(conv, row);
  });

  function resolveMetaForChat(convIdNorm) {
    if (!convIdNorm) return undefined;
    const direct = conversationLastMeta.get(convIdNorm);
    if (direct) return direct;
    let best;
    for (const [sk, cid] of sessionToConversation) {
      if (cid !== convIdNorm) continue;
      const m = sessionLastMeta.get(sk);
      if (!m) continue;
      if (!best || m.ts > best.ts) best = m;
    }
    return best;
  }

  api.on(
    "message_sending",
    async (event, ctx) => {
      try {
        const metaChannel = event.metadata && typeof event.metadata === "object" ? event.metadata.channel : undefined;
        const ch = ctx.channelId ?? metaChannel;
        if (ch && String(ch).toLowerCase() !== "telegram") return;

        let raw = typeof event.content === "string" ? event.content : "";
        if (!raw) return;

        const convId = normId(ctx.conversationId ?? event.to);
        const meta = resolveMetaForChat(convId);

        const model = meta?.model || "";
        const agentId = meta?.agentId;

        if (agentId === "note_taker") {
          raw = stripNoteTakerServicePrefix(raw);
        }

        const modelIcon = modelTierIcon(model);
        const agentName = resolveAgentLabel(api, agentId);

        const prefix = `[${modelIcon}] [${agentName}]\n\n`;

        return { content: prefix + raw, parse_mode: 'Markdown' };
      } catch (e) {
        api.logger.error("message-signature:", e);
      }
    },
    { priority: 100 }
  );
};
