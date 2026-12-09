#!/bin/bash
set -e
cat > /etc/systemd/system/llbot.service <<'EOF'
[Unit]
Description=LuckyLillia LLBot (QQ OneBot 11)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=/opt/lucky
ExecStart=/opt/lucky/start.sh --headless
Restart=always
RestartSec=5
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
pkill -f 'bin/llbot' 2>/dev/null || true
pkill -f 'LuckyLillia' 2>/dev/null || true
sleep 3
systemctl enable llbot.service
systemctl restart llbot.service
sleep 28
echo '=== service ==='
systemctl is-active llbot.service
echo '=== port 3001 ==='
ss -tln | grep 3001 || echo 'not listening'
echo '=== login-state ==='
H=0d4e9ea924b4675eb6f6d6ebf1afc80435121926f9b8315a90e33ed5f7ddbab5
curl -s -m 10 -H "x-webui-token: $H" http://127.0.0.1:3080/api/login-state
echo
