#!/usr/bin/env bash
# Проверка зеркал Piped с вашей сети. Нужны curl и jq (pkg install curl jq).
ORIGIN="https://kpblm4ik.github.io"; VID="dQw4w9WgXcQ"
LIST="https://pipedapi.kavin.rocks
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
EXTRA=$(curl -s -m 10 https://piped-instances.kavin.rocks/ | jq -r '.[].api_url' 2>/dev/null)
LIST=$(printf '%s\n%s\n' "$LIST" "$EXTRA" | sort -u | grep .)
OK=()
check(){
  h="$1"; t=$(mktemp)
  hd=$(curl -s -m 8 -D - -H "Origin: $ORIGIN" -o "$t" "$h/search?q=test&filter=music_songs")
  n=$(jq '.items|length' "$t" 2>/dev/null); n=${n:-0}
  cors=$(printf '%s' "$hd" | grep -ic '^access-control-allow-origin')
  u=$(curl -s -m 10 "$h/streams/$VID" | jq -r '[.audioStreams[]?|select(.url)][0].url' 2>/dev/null)
  a=0; [ -n "$u" ] && [ "$u" != null ] && a=$(curl -s -m 10 -r 0-1000 -o /dev/null -w '%{http_code}' "$u")
  rm -f "$t"
  st=BAD; [ "$n" -gt 0 ] && [ "$cors" -gt 0 ] && { [ "$a" = 200 ] || [ "$a" = 206 ]; } && st=OK
  echo "$st $h items=$n cors=$cors audio=$a"
}
for h in $LIST; do check "$h" & done | sort | tee /tmp/m.txt
echo; echo "=== вставьте в index.html (const PIPED=...) ==="
echo "const PIPED=[$(grep '^OK' /tmp/m.txt | awk '{printf "%s'\''%s'\''", (c++?",":""), $2}')];"
