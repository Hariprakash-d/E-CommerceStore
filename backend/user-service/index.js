const http = require('http');
const PORT = 3001;
http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('user Service Running');
}).listen(PORT, '0.0.0.0', () => console.log(`User service on ${PORT}`));
