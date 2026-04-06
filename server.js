const express = require('express');
const { spawn, exec } = require('child_process');
const path = require('path');

const app = express();
const PORT = 3000;

// Serve static files from the 'public' directory
app.use(express.static(path.join(__dirname, 'public')));
app.use(express.json());

// API endpoint to trigger the bash script
app.get('/api/run-hardening', (req, res) => {
    // We set headers to stream the response as it comes in
    res.setHeader('Content-Type', 'text/plain; charset=utf-8');
    res.setHeader('Transfer-Encoding', 'chunked');

    res.write("[SERVER] Starting Orchestrator Script...\n\n");

    // Spawn the bash script process
    // WARNING: 'sudo' usually requires a password, but inside this script for a demo we'll trigger the script directly.
    // Assuming the user runs `node server.js` as root or has passwordless sudo setup.
    // Note: Use 'bash' to explicitly interpret the script
    const process = spawn('sudo', ['./main.sh'], { cwd: __dirname });

    process.stdout.on('data', (data) => {
        res.write(data.toString());
    });

    process.stderr.on('data', (data) => {
        res.write(`[ERROR]: ${data.toString()}`);
    });

    process.on('close', (code) => {
        res.write(`\n\n[SERVER] Process completed with exit code: ${code}`);
        res.end();
    });
    
    process.on('error', (err) => {
        res.write(`\n\n[FATAL SERVER ERROR]: Failed to start subprocess. ${err.message}`);
        res.end();
    });
});

// API endpoint to get current server firewall status
app.get('/api/status', (req, res) => {
    exec('sudo ufw status', (error, stdout, stderr) => {
        if (error) {
            res.json({ status: 'error', data: stderr || error.message });
            return;
        }
        res.json({ status: 'success', data: stdout });
    });
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`\n=================================================`);
    console.log(`[🚀] Security Dashboard is running!`);
    console.log(`[🌐] Access it at: http://localhost:${PORT}`);
    console.log(`=================================================\n`);
});
