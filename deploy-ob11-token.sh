#!/bin/bash
python3 - <<'PY'
import json
p = '/opt/lucky/bin/llbot/data/instances/default/plugins.json'
d = json.load(open(p))
for e in d['entries']:
    if e.get('name') == '@luckylillia-dev/plugin-onebot11':
        cfg = e.setdefault('config', {})
        conns = cfg.setdefault('connect', [])
        for c in conns:
            if c.get('type') == 'ws':
                c['enable'] = True
                c['host'] = '0.0.0.0'
                c['port'] = 3001
                c['token'] = 'wristfeed2026'
        print('ws token set')
json.dump(d, open(p, 'w'), ensure_ascii=False, indent=2)
PY
pkill -f 'bin/llbot' 2>/dev/null || true
pkill -f 'LuckyLillia' 2>/dev/null || true
sleep 3
cd /opt/lucky
nohup ./start.sh --headless > start.log 2>&1 &
sleep 25
echo '=== port 3001 ==='
ss -tln | grep 3001 || echo 'not listening'
echo '=== login-state ==='
H=0d4e9ea924b4675eb6f6d6ebf1afc80435121926f9b8315a90e33ed5f7ddbab5
curl -s -m 10 -H "x-webui-token: $H" http://127.0.0.1:3080/api/login-state
echo
f=$(ls -t /opt/lucky/bin/llbot/data/logs/llbot-*.log | head -1)
grep -iE 'onebot|ob11' "$f" | tail -3
