#!/bin/bash
# YouTube Premium 地区检测 (参考 xykt/RegionRestrictionCheck)

tmpresult=$(curl --max-time 10 -sSL \
    -H "Accept-Language: en" \
    -b "YSC=BiCUU3-5Gdk; CONSENT=YES+cb.20220301-11-p0.en+FX+700; GPS=1; VISITOR_INFO1_LIVE=4VwPMkB7W5A; PREF=tz=Asia.Shanghai; _gcl_au=1.1.1809531354.1646633279" \
    "https://www.youtube.com/premium" 2>&1)

if [[ "$tmpresult" == "curl"* ]]; then
    echo "No"
    exit 0
fi

isCN=$(echo $tmpresult | grep 'www.google.cn')
if [ -n "$isCN" ]; then
    echo "No"
    exit 0
fi

isNotAvailable=$(echo $tmpresult | grep 'Premium is not available in your country')
region=$(echo $tmpresult | grep "countryCode" | sed 's/.*"countryCode"//' | cut -f2 -d'"')
isAvailable=$(echo $tmpresult | grep 'ad-free')

if [ -n "$isNotAvailable" ]; then
    echo "No"
elif [ -n "$isAvailable" ] && [ -n "$region" ]; then
    echo "Yes"
elif [ -z "$region" ] && [ -n "$isAvailable" ]; then
    echo "Yes"
else
    echo "No"
fi
