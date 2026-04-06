#!/bin/bash
# Google Gemini 地区检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

tmpresult=$(curl --user-agent "${UA_Browser}" -sL --max-time 10 "https://gemini.google.com" 2>&1)

if [[ "$tmpresult" = "curl"* ]]; then
    echo "No"
    exit 0
fi

result=$(echo "$tmpresult" | grep -q '45631641,null,true' && echo "Yes" || echo "")
countrycode=$(echo "$tmpresult" | grep -o ',2,1,200,"[A-Z]\{3\}"' | sed 's/,2,1,200,"//;s/"//' || echo "")

if [ -n "$result" ] && [ -n "$countrycode" ]; then
    echo "Yes"
elif [ -n "$result" ]; then
    echo "Yes"
else
    echo "No"
fi
