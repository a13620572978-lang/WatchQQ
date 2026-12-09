#!/bin/bash
set -e
CFG=/root/.cloudflared/dsh-config.yml
cp "$CFG" "$CFG.bak.$(date +%s)"
cat > "$CFG" <<'EOF'
tunnel: 442640d4-1f4a-441b-9072-d2ddaf64a65f
credentials-file: /root/.cloudflared/442640d4-1f4a-441b-9072-d2ddaf64a65f.json

ingress:
  - hostname: dsh.watchqq-nany.asia
    service: http://192.168.3.210:3999
  - hostname: dsh.jojo-nana.store
    service: http://192.168.3.210:3999
  - hostname: qq.watchqq-nany.asia
    service: http://192.168.3.210:3001
  - service: http_status:404
EOF
echo '--- config written ---'
cat "$CFG"

echo '--- dns record ---'
TOKEN=cfut_uuJvwdiddJJGnCZX2HC5rY9AQ3MgMcsDpPXJvImB419aa724
ZONE=27480bd4413ce77959e41c1856dbd1a8
EXIST=$(curl -s -H "Authorization: Bearer $TOKEN" "https://api.cloudflare.com/client/v4/zones/$ZONE/dns_records?name=qq.watchqq-nany.asia" | python3 -c "import json,sys;d=json.load(sys.stdin);r=d.get('result') or [];print(r[0]['id'] if r else '')")
if [ -z "$EXIST" ]; then
  curl -s -X POST -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
    -d '{"type":"CNAME","name":"qq.watchqq-nany.asia","content":"442640d4-1f4a-441b-9072-d2ddaf64a65f.cfargotunnel.com","proxied":true,"ttl":1}' \
    "https://api.cloudflare.com/client/v4/zones/$ZONE/dns_records" | python3 -c "import json,sys;d=json.load(sys.stdin);print('create ok=',d.get('success'),(d.get('result') or {}).get('name'))"
else
  echo "exists: $EXIST"
fi

echo '--- restart tunnel ---'
systemctl restart dsh-tunnel
sleep 12
systemctl is-active dsh-tunnel
journalctl -u dsh-tunnel -n 5 --no-pager | tail -5

echo '--- probe http ---'
curl -s -o /dev/null -w 'qq.watchqq-nany.asia http=%{http_code}\n' -m 20 https://qq.watchqq-nany.asia/
