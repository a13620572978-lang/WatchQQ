#!/bin/bash
H=0d4e9ea924b4675eb6f6d6ebf1afc80435121926f9b8315a90e33ed5f7ddbab5
rm -f /tmp/qr.png /tmp/qr.json
curl -s -m 40 -H "x-webui-token: $H" 'http://127.0.0.1:3080/api/login-qrcode?refresh=1' -o /tmp/qr.json
python3 - <<'PY'
import json, base64, os
try:
    d = json.load(open('/tmp/qr.json'))
except Exception as e:
    print('json-error', e, open('/tmp/qr.json','rb').read()[:200]); raise SystemExit
print('success=', d.get('success'), 'message=', d.get('message'))
b = d.get('pngBase64QrcodeData')
if not b and isinstance(d.get('data'), dict):
    b = d['data'].get('pngBase64QrcodeData')
if b:
    if ',' in b: b = b.split(',', 1)[1]
    raw = base64.b64decode(b)
    open('/tmp/qr.png','wb').write(raw)
    print('png bytes=', len(raw))
else:
    print('no png; payload keys:', list(d.keys()))
PY
