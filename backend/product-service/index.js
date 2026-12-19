const http = require('http');
const PORT = 3002;
http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('products Service Running');
}).listen(PORT, '0.0.0.0', () => console.log(`Products service on ${PORT}`));
