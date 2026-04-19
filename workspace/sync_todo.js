const fs = require('fs');
const https = require('https');

const TODO_FILE = '/root/.openclaw/workspace/TODO.md';
const PAGE_ID = '34680730-755d-8111-a670-d12543038d16';
const NOTION_API_KEY = process.env.NOTION_API_KEY;

let isSyncing = false;

function request(path, method = 'GET', data = null) {
    return new Promise((resolve, reject) => {
        const options = {
            hostname: 'api.notion.com',
            path: path,
            method: method,
            headers: {
                'Authorization': `Bearer ${NOTION_API_KEY}`,
                'Notion-Version': '2022-06-28',
                'Content-Type': 'application/json'
            }
        };

        console.log(`[${new Date().toISOString()}] Requesting: ${method} ${path}`);

        const req = https.request(options, (res) => {
            let body = '';
            res.on('data', chunk => body += chunk);
            res.on('end', () => {
                if (res.statusCode >= 200 && res.statusCode < 300) {
                    try {
                        resolve(body ? JSON.parse(body) : {});
                    } catch (e) {
                        resolve({});
                    }
                } else {
                    reject(new Error(`Request failed ${res.statusCode}: ${body}`));
                }
            });
        });
        req.on('error', (err) => {
            console.error(`Request error for ${path}:`, err);
            reject(err);
        });
        if (data) req.write(JSON.stringify(data));
        req.end();
    });
}

function parseHierarchy(lines) {
    const root = { children: [] };
    const stack = [{ depth: -1, node: root }];

    for (const line of lines) {
        if (!line.trim()) continue;
        
        let indent, checked, text, isTodo = false;
        
        const todoMatch = line.match(/^(\s*)- \[( |x)\] (.*)/);
        const bulletMatch = line.match(/^(\s*)- (.*)/);
        
        if (todoMatch) {
            indent = todoMatch[1].length;
            checked = todoMatch[2] === 'x';
            text = todoMatch[3].trim();
            isTodo = true;
        } else if (bulletMatch) {
            indent = bulletMatch[1].length;
            text = bulletMatch[2].trim();
            isTodo = false;
        } else {
            continue;
        }

        let node;
        if (isTodo) {
            node = {
                type: 'to_do',
                to_do: {
                    rich_text: [{ type: 'text', text: { content: text } }],
                    checked: checked
                },
                children: []
            };
        } else {
            node = {
                type: 'bulleted_list_item',
                bulleted_list_item: {
                    rich_text: [{ type: 'text', text: { content: text } }]
                },
                children: []
            };
        }

        while (stack.length > 1 && stack[stack.length - 1].depth >= indent) {
            stack.pop();
        }

        stack[stack.length - 1].node.children.push(node);
        stack.push({ depth: indent, node: node });
    }
    return root.children;
}

async function appendBlocks(parentId, nodes) {
    if (!nodes || nodes.length === 0) return;
    
    // Upload top-level nodes without children first
    const blocksWithoutChildren = nodes.map(node => ({
        object: 'block',
        type: node.type,
        [node.type]: node[node.type]
    }));

    const response = await request(`/v1/blocks/${parentId}/children`, 'PATCH', {
        children: blocksWithoutChildren
    });

    if (!response.results) return;

    // Now append children recursively
    for (let i = 0; i < nodes.length; i++) {
        if (nodes[i].children && nodes[i].children.length > 0) {
            const newBlockId = response.results[i].id;
            await appendBlocks(newBlockId, nodes[i].children);
        }
    }
}

async function sync() {
    if (isSyncing) return;
    isSyncing = true;
    console.log(`[${new Date().toISOString()}] Starting sync...`);
    
    try {
        if (!fs.existsSync(TODO_FILE)) {
            console.log('TODO file not found.');
            isSyncing = false;
            return;
        }
        
        const content = fs.readFileSync(TODO_FILE, 'utf-8');
        const lines = content.split('\n');
        const hierarchy = parseHierarchy(lines);

        // Clear existing blocks
        const currentData = await request(`/v1/blocks/${PAGE_ID}/children`);
        if (currentData.results) {
            for (const block of currentData.results) {
                try {
                    await request(`/v1/blocks/${block.id}`, 'DELETE');
                } catch (e) {
                    console.error(`Failed to delete block ${block.id}:`, e.message);
                }
            }
        }

        // Batch upload via recursive appending
        if (hierarchy.length > 0) {
            await appendBlocks(PAGE_ID, hierarchy);
        }

        console.log(`[${new Date().toISOString()}] Sync complete.`);
    } catch (err) {
        console.error(`[${new Date().toISOString()}] Sync failed:`, err);
    } finally {
        isSyncing = false;
    }
}

// Initial sync
sync();

// Watch for file changes
let timer;
fs.watch(TODO_FILE, (eventType) => {
    if (eventType === 'change') {
        clearTimeout(timer);
        timer = setTimeout(sync, 2000);
    }
});
