#!/bin/bash
# DAZN 地区检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

tmpresult=$(curl -sS --max-time 10 -X POST \
    -H "Content-Type: application/json" \
    -d '{"LandingPageKey":"generic","Languages":"zh-CN,zh,en","Platform":"web","PlatformAttributes":{},"Manufacturer":"","PromoCode":"","Version":"2"}' \
    "https://startup.core.indazn.com/misl/v5/Startup" 2>&1)

if [[ "$tmpresult" == "curl"* ]]; then
    echo "No"
    exit 0
fi

isAllowed=$(echo $tmpresult | python3 -m json.tool 2>/dev/null | grep 'isAllowed' | awk '{print $2}' | cut -f1 -d',')

if [[ "$isAllowed" == "true" ]]; then
    echo "Yes"
elif [[ "$isAllowed" == "false" ]]; then
    echo "No"
else
    echo "No"
fi
