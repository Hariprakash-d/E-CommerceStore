const http = require('http');
const PORT = 3003;
http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('orders Service Running');
}).listen(PORT, '0.0.0.0', () => console.log(`Orders service on ${PORT}`));
