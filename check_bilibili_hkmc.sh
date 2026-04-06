#!/bin/bash
# Bilibili 港澳台限定检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

randsession="$(cat /dev/urandom 2>/dev/null | head -n 32 | md5sum 2>/dev/null | head -c 32)"
if [ -z "$randsession" ]; then
    randsession="$(date +%s%N | md5sum 2>/dev/null | head -c 32)"
fi

result=$(curl --user-agent "${UA_Browser}" -fsSL --max-time 10 \
    "https://api.bilibili.com/pgc/player/web/playurl?avid=18281381&cid=29892777&qn=0&type=&otype=json&ep_id=183799&fourk=1&fnver=0&fnval=16&session=${randsession}&module=bangumi" 2>&1)

if [[ "$result" == "curl"* ]]; then
    echo "No"
    exit 0
fi

code="$(echo "${result}" | python3 -m json.tool 2>/dev/null | grep '"code"' | head -1 | awk '{print $2}' | cut -d ',' -f1)"

if [ "${code}" = "0" ]; then
    echo "Yes"
elif [ "${code}" = "-10403" ]; then
    echo "No"
else
    echo "No"
fi
