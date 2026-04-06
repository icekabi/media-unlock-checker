#!/bin/bash
# Reddit 检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

resp=$(curl -fsL --user-agent "${UA_Browser}" --max-time 10 --write-out '\n%{http_code}' "https://www.reddit.com/" 2>&1)
http_code=$(printf '%s' "$resp" | tail -n 1 | tr -d '\r')

case "$http_code" in
    000)
        echo "No"
        ;;
    403)
        echo "No"
        ;;
    200)
        echo "Yes"
        ;;
    *)
        echo "No"
        ;;
esac
