export default async function(event, ctx) {
  // Проверяем, что сообщение пришло в Telegram
  if (ctx.channelId !== "telegram") return;

  // Проверяем, есть ли message_thread_id (топик)
  const msg = event.message || event.raw?.message;
  if (!msg || !msg.message_thread_id) return;

  // Если это голосовое сообщение — просто логируем, чтобы не крашить систему
  if (msg.voice || msg.audio) {
    console.log("Detected voice message in topic", msg.message_thread_id, "Voice handling logic is temporarily disabled to maintain stability.");
  }
}
