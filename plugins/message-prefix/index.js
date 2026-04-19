const fs = require('fs');
const path = require('path');

const REGISTRY_PATH = path.join(process.env.HOME, '.openclaw/workspace/agents_registry.json');

function getAgentInfo() {
  try {
    if (fs.existsSync(REGISTRY_PATH)) {
      const data = JSON.parse(fs.readFileSync(REGISTRY_PATH, 'utf8'));
      return data;
    }
  } catch (e) {
    console.error('Failed to read agents_registry.json', e);
  }
  return {};
}

module.exports = {
  hooks: {
    'agent:message:before_send': async (ctx) => {
      const { message, model, agentId } = ctx;
      if (!message || typeof message.text !== 'string') return;

      const registry = getAgentInfo();
      const agentInfo = registry[agentId] || { name: 'Agent', emoji: '🤖' };
      
      let modelColor = '⚪';
      if (model && model.includes('pro')) {
        modelColor = '🟡';
      } else if (model && model.includes('flash-lite')) {
        modelColor = '🟢';
      }

      const prefix = `[${modelColor}] [${agentInfo.emoji} ${agentInfo.name}]\n`;
      message.text = prefix + message.text;
    }
  }
};