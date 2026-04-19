export default function (api) {
  api.on("message_sending", (event, ctx) => {
    // Let's log it to see
    api.logger.info("message_sending intercepted: " + JSON.stringify(event.metadata));
  });
}
