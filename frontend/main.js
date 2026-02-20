import { ethers } from 'ethers';

let provider, signer, userAddress;
let rltBalance = 0;

// Tab system
document.querySelectorAll('.tab').forEach(tab => {
    tab.addEventListener('click', () => {
        const tabName = tab.dataset.tab;
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        tab.classList.add('active');
        document.querySelectorAll('.tab-content').forEach(content => {
            content.classList.remove('active');
        });
        document.getElementById(`${tabName}-tab`).classList.add('active');
    });
});

// Connect wallet
document.getElementById('connectBtn').addEventListener('click', async () => {
    if (!window.ethereum) {
        alert('Please install MetaMask!');
        return;
    }

    try {
        provider = new ethers.BrowserProvider(window.ethereum);
        await provider.send("eth_requestAccounts", []);
        signer = await provider.getSigner();
        userAddress = await signer.getAddress();

        document.getElementById('connectBtn').textContent = 
            `${userAddress.slice(0, 6)}...${userAddress.slice(-4)}`;

        // Update stats with demo data
        document.getElementById('totalRLT').textContent = '2,345';
        document.getElementById('totalTasks').textContent = '42';
        document.getElementById('userRank').textContent = '#127';
        document.getElementById('rltBalance').textContent = '2,345 RLT';

        console.log('🤖 Wallet connected:', userAddress);
        showNotification('Wallet connected! Start earning RLT!');
    } catch (error) {
        console.error(error);
        alert('Failed to connect wallet');
    }
});

function showNotification(message) {
    console.log('✅', message);
    // In production, use toast library
}

// Animate stats on load
window.addEventListener('load', () => {
    animateValue('totalRLT', 0, 2345, 2000);
    animateValue('totalTasks', 0, 42, 1500);
});

function animateValue(id, start, end, duration) {
    const element = document.getElementById(id);
    if (!element) return;
    
    const range = end - start;
    const increment = range / (duration / 16);
    let current = start;
    
    const timer = setInterval(() => {
        current += increment;
        if (current >= end) {
            current = end;
            clearInterval(timer);
        }
        element.textContent = Math.floor(current).toLocaleString();
    }, 16);
}

console.log('🤖 RLT Platform loaded!');
