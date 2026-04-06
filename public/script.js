document.addEventListener('DOMContentLoaded', () => {
    const runBtn = document.getElementById('runBtn');
    const refreshBtn = document.getElementById('refreshBtn');
    const terminalOutput = document.getElementById('terminalOutput');
    const ufwStatusLabel = document.getElementById('ufwStatus');

    function appendToTerminal(text, type = 'normal') {
        const span = document.createElement('span');
        
        // Basic coloring mapping
        if(text.includes('[*]')) span.style.color = '#00ff80'; // Action
        else if(text.includes('[>]')) span.style.color = '#00ffff'; // Header
        else if(text.includes('[-]')) span.style.color = '#ff3333'; // Error
        else if(text.includes('Warning')) span.style.color = '#ffbd2e'; // Warning
        
        if(type === 'error') span.style.color = '#ff3333';
        
        span.textContent = text;
        terminalOutput.appendChild(span);
        
        // Auto-scroll to bottom
        terminalOutput.scrollTop = terminalOutput.scrollHeight;
    }

    async function checkStatus() {
        ufwStatusLabel.textContent = "Checking...";
        ufwStatusLabel.className = "value";
        
        try {
            const res = await fetch('/api/status');
            const data = await res.json();
            
            if (data.status === 'success') {
                if(data.data.includes('Status: active')) {
                    ufwStatusLabel.textContent = "ACTIVE";
                    ufwStatusLabel.classList.remove('inactive');
                } else {
                    ufwStatusLabel.textContent = "INACTIVE";
                    ufwStatusLabel.classList.add('inactive');
                }
            } else {
                ufwStatusLabel.textContent = "ERROR";
                ufwStatusLabel.classList.add('inactive');
            }
        } catch(e) {
            ufwStatusLabel.textContent = "OFFLINE";
            ufwStatusLabel.classList.add('inactive');
        }
    }

    runBtn.addEventListener('click', async () => {
        // Disable button during run
        runBtn.disabled = true;
        runBtn.innerHTML = "DEPLOYING...";
        terminalOutput.innerHTML = ""; // Clear terminal
        
        appendToTerminal("> SYSTEM OVERRIDE INITIATED\n", 'normal');
        appendToTerminal("> Connecting to local execution environment...\n\n", 'normal');

        try {
            const response = await fetch('/api/run-hardening');
            const reader = response.body.getReader();
            const decoder = new TextDecoder("utf-8");

            while (true) {
                const { done, value } = await reader.read();
                if (done) break;
                
                const chunk = decoder.decode(value);
                appendToTerminal(chunk);
            }
        } catch (err) {
            appendToTerminal(`\n\n[FATAL] Web interface lost connection to server: ${err.message}`, 'error');
        } finally {
            runBtn.disabled = false;
            runBtn.innerHTML = "DEPLOYMENT COMPLETE";
            setTimeout(() => {
                runBtn.innerHTML = `<span class="btn-text">INITIALIZE DEPLOYMENT</span><div class="btn-glitch"></div>`;
            }, 3000);
            
            // Re-check status after completion
            setTimeout(checkStatus, 2000); 
        }
    });

    refreshBtn.addEventListener('click', checkStatus);

    // Initial check on load
    checkStatus();
});
