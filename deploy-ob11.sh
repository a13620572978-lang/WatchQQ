#!/bin/bash
set -e
python3 - <<'PY'
import json
p = '/opt/lucky/bin/llbot/data/instances/default/settings.json'
d = json.load(open(p))
d['ob11'] = {
    'enable': True,
    'connect': [
        {'type': 'ws', 'enable': True, 'host': '0.0.0.0', 'port': 3001,
         'heartInterval': 60000, 'token': '', 'reportSelfMessage': False,
         'reportOfflineMessage': False, 'messageFormat': 'array', 'debug': False},
        {'type': 'ws-reverse', 'enable': False, 'url': '', 'heartInterval': 60000,
         'token': '', 'reportSelfMessage': False, 'reportOfflineMessage': False,
         'messageFormat': 'array', 'debug': False},
        {'type': 'http', 'enable': False, 'host': '127.0.0.1', 'port': 3000,
         'token': '', 'reportSelfMessage': False, 'reportOfflineMessage': False,
         'messageFormat': 'array', 'debug': False},
        {'type': 'http-post', 'enable': False, 'url': '', 'enableHeart': False,
         'heartInterval': 60000, 'token': '', 'reportSelfMessage': False,
         'reportOfflineMessage': False, 'messageFormat': 'array', 'debug': False},
    ],
}
json.dump(d, open(p, 'w'), ensure_ascii=False, indent=2)
print('ob11 written: ws 0.0.0.0:3001')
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
echo '=== bots ==='
curl -s -m 10 -H "x-webui-token: $H" http://127.0.0.1:3080/api/bots
echo
