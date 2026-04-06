#!/bin/bash
# TikTok 地区检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

Ftmpresult=$(curl --user-agent "${UA_Browser}" -sL -m 10 "https://www.tiktok.com/" 2>&1)
[[ "$Ftmpresult" = *"Please wait..."* ]] && Ftmpresult=$(curl --user-agent "${UA_Browser}" -sL -m 10 "https://www.tiktok.com/explore" 2>&1)

if [[ "$Ftmpresult" = "curl"* ]]; then
    echo "No"
    exit 0
fi

FRegion=$(echo $Ftmpresult | grep '"region":' | sed 's/.*"region"//' | cut -f2 -d'"')
if [ -n "$FRegion" ]; then
    echo "Yes"
    exit 0
fi

# 第二次尝试用 gzip
STmpresult=$(curl --user-agent "${UA_Browser}" -sL -m 10 \
    -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.9" \
    -H "Accept-Encoding: gzip" -H "Accept-Language: en" \
    "https://www.tiktok.com" | gunzip 2>/dev/null)
[[ "$Ftmpresult" = *"Please wait..."* ]] && STmpresult=$(curl --user-agent "${UA_Browser}" -sL -m 10 \
    -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.9" \
    -H "Accept-Encoding: gzip" -H "Accept-Language: en" \
    "https://www.tiktok.com/explore" | gunzip 2>/dev/null)

SRegion=$(echo $STmpresult | grep '"region":' | sed 's/.*"region"//' | cut -f2 -d'"')
if [ -n "$SRegion" ]; then
    echo "Yes"
else
    echo "No"
fi
