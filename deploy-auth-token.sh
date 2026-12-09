#!/bin/bash
H=0d4e9ea924b4675eb6f6d6ebf1afc80435121926f9b8315a90e33ed5f7ddbab5
TOK='eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIzNjAxYmU5Ni1hZTFkLTRhMDMtYWVkMS00YjhjMjIyODdjNDYiLCJqdGkiOiIwMDc1MzQyZC0xMWRiLTQ0ZGQtYWY3Zi00Y2Q2NWQzNDQ4MzYiLCJraW5kIjoiY2xpZW50IiwiaWF0IjoxNzk2NTU2NDU3LCJleHAiOjQ5NTAxNTY0NTd9.tULfGA1G6or74pvXlnjMK40nSxisLPnbmQOGetyBOJw'
echo '=== set auth-token ==='
curl -s -m 30 -X POST -H 'Content-Type: application/json' -H "x-webui-token: $H" -d "{\"token\":\"$TOK\"}" http://127.0.0.1:3080/api/auth-token
echo
sleep 3
echo '=== auth status ==='
curl -s -m 15 -H "x-webui-token: $H" http://127.0.0.1:3080/api/auth-token/status
echo
echo '=== login state ==='
curl -s -m 15 -H "x-webui-token: $H" http://127.0.0.1:3080/api/login-state
echo
