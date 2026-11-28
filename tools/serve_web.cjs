'use strict';
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const types = { '.html': 'text/html; charset=utf-8', '.js': 'application/javascript', '.wasm': 'application/wasm', '.pck': 'application/octet-stream', '.png': 'image/png', '.svg': 'image/svg+xml', '.json': 'application/json' };
function createServer(directory, prefix = '/Midnight-Hospital/') {
  const root = path.resolve(directory);
  const server = http.createServer((req, res) => {
    let route;
    try { route = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); } catch { res.writeHead(400).end(); return; }
    if (!route.startsWith(prefix)) { res.writeHead(404).end('Not found'); return; }
    let file = path.resolve(root, route.slice(prefix.length) || 'index.html');
    if (!file.startsWith(root + path.sep) && file !== root) { res.writeHead(403).end(); return; }
    if (!fs.existsSync(file) || !fs.statSync(file).isFile()) { res.writeHead(404).end('Not found'); return; }
    res.writeHead(200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream', 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' });
    fs.createReadStream(file).pipe(res);
  });
  return server;
}
module.exports = { createServer };
if (require.main === module) {
  const directory = process.argv[2] || 'build/web';
  const port = Number(process.argv[3] || 8060);
  const server = createServer(directory);
  server.listen(port, '127.0.0.1', () => console.log(`Serving ${path.resolve(directory)} at http://127.0.0.1:${port}/Midnight-Hospital/`));
}
