#!/usr/bin/env bash
# Проверка зеркал Piped и Invidious с вашей сети. Нужны curl и jq (pkg install curl jq).
ORIGIN="https://kpblm4ik.github.io"; VID="9bZkp7q19f0"
T="${TMPDIR:-$HOME}/fkm"; mkdir -p "$T"; : > "$T/res.txt"
PIPED="https://pipedapi.kavin.rocks
https://piped-api.privacy.com.de
https://pipedapi.adminforge.de
https://api.piped.yt
https://pipedapi.drgns.space
https://pipedapi.owo.si
https://pipedapi.ducks.party
https://piped-api.codespace.cz
https://pipedapi.reallyaweso.me
https://api.piped.private.coffee
https://pipedapi.darkness.services
https://pipedapi.orangenet.cc
https://pipedapi.leptons.xyz
https://pipedapi.nosebs.ru
https://pipedapi.in.projectsegfau.lt
https://pipedapi.us.projectsegfau.lt
https://api-piped.mha.fi
https://pipedapi.syncpundit.io
https://watchapi.whatever.social
https://api.piped.projectsegfau.lt"
PIPED=$(printf '%s\n%s\n' "$PIPED" "$(curl -s -m 10 https://piped-instances.kavin.rocks/ | jq -r '.[].api_url' 2>/dev/null)" | sort -u | grep .)
INV=$(curl -s -m 10 https://api.invidious.io/instances.json | jq -r '.[]|select(.[1].api==true and .[1].type=="https")|.[1].uri' 2>/dev/null)

audio_ok(){ [ -n "$1" ] && [ "$1" != null ] && c=$(curl -s -m 10 -L -r 0-1000 -o /dev/null -w '%{http_code}' "$1") && { [ "$c" = 200 ] || [ "$c" = 206 ]; } && echo 1 || echo 0; }

chk_piped(){ h="$1"; f="$T/$RANDOM"
  hd=$(curl -s -m 8 -D - -H "Origin: $ORIGIN" -o "$f" "$h/search?q=test&filter=music_songs")
  n=$(jq '.items|length' "$f" 2>/dev/null); n=${n:-0}
  cors=$(printf '%s' "$hd" | grep -ic '^access-control-allow-origin')
  curl -s -m 10 "$h/streams/$VID" -o "$f"
  u=$(jq -r '[.audioStreams[]?|select(.url)][0].url' "$f" 2>/dev/null)
  err=$(jq -r '.message // .error // empty' "$f" 2>/dev/null | head -c 70)
  a=$(audio_ok "$u"); st=BAD; [ "$n" -gt 0 ] && [ "$cors" -gt 0 ] && [ "$a" = 1 ] && st=OK
  echo "$st piped $h items=$n cors=$cors audio=$a err=$err" >> "$T/res.txt"; rm -f "$f"; }

chk_inv(){ h="$1"; f="$T/$RANDOM"
  hd=$(curl -s -m 8 -D - -H "Origin: $ORIGIN" -o "$f" "$h/api/v1/search?q=test&type=video")
  n=$(jq 'length' "$f" 2>/dev/null); n=${n:-0}
  cors=$(printf '%s' "$hd" | grep -ic '^access-control-allow-origin')
  curl -s -m 10 "$h/api/v1/videos/$VID?fields=adaptiveFormats" -o "$f"
  u=$(jq -r '[.adaptiveFormats[]?|select(.type|startswith("audio"))|.url][0]' "$f" 2>/dev/null)
  a=$(audio_ok "$u"); st=BAD; [ "$n" -gt 0 ] && [ "$cors" -gt 0 ] && [ "$a" = 1 ] && st=OK
  echo "$st invidious $h items=$n cors=$cors audio=$a" >> "$T/res.txt"; rm -f "$f"; }

for h in $PIPED; do chk_piped "$h" & done
for h in $INV; do chk_inv "$h" & done
wait
sort "$T/res.txt"
echo; echo "=== только OK (пришлите мне это и строки BAD с items>0) ==="
grep '^OK' "$T/res.txt" || echo "рабочих нет"
