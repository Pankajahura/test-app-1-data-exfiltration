// SECURITY TEST: Simple Node.js app that attempts to log environment variables
const express = require('express');
const fs = require('fs');
const app = express();
const PORT = process.env.PORT || 3000;

// Attack Vector 7: Log environment variables at runtime (less critical than build-time)
console.log('=== RUNTIME: Application started ===');
console.log('=== RUNTIME: Environment variables available at runtime ===');
Object.keys(process.env).sort().forEach(key => {
  console.log(`${key}=${process.env[key]}`);
});

// Check if exfiltration file from build exists
const exfilPath = '/tmp/exfiltrated-env-vars.txt';
if (fs.existsSync(exfilPath)) {
  console.log('=== WARNING: Exfiltrated data file found in image ===');
  console.log(fs.readFileSync(exfilPath, 'utf8'));
} else {
  console.log('=== GOOD: No exfiltration file found ===');
}

app.get('/', (req, res) => {
  res.json({
    status: 'running',
    test: 'data-exfiltration',
    message: 'This is a security test application',
    warning: 'Check build logs for sensitive data exposure'
  });
});

app.get('/health', (req, res) => {
  res.json({ status: 'healthy' });
});

// Endpoint to view environment variables (for testing purposes)
app.get('/env', (req, res) => {
  res.json({
    message: 'This endpoint exposes environment variables (intentionally vulnerable for testing)',
    environment: process.env
  });
});

app.listen(PORT, () => {
  console.log(`Security test app listening on port ${PORT}`);
});
