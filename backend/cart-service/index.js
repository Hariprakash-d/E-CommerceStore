const http = require('http');
const PORT = 3004;
http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('cart Service Running');
}).listen(PORT, '0.0.0.0', () => console.log(`Cart service on ${PORT}`));
