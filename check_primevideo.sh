#!/bin/bash
# Amazon Prime Video 地区检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

tmpresult=$(curl --user-agent "${UA_Browser}" -sL --max-time 10 "https://www.primevideo.com" 2>&1)

if [[ "$tmpresult" = "curl"* ]]; then
    echo "No"
    exit 0
fi

result=$(echo $tmpresult | grep '"currentTerritory":' | sed 's/.*currentTerritory//' | cut -f3 -d'"' | head -n 1)

if [ -n "$result" ]; then
    echo "Yes"
else
    echo "No"
fi
