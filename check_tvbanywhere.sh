#!/bin/bash
# TVBAnywhere+ 地区检测 (参考 xykt/RegionRestrictionCheck)

tmpresult=$(curl -s --max-time 10 "https://uapisfm.tvbanywhere.com.sg/geoip/check/platform/android" 2>&1)

if [ -z "$tmpresult" ]; then
    echo "No"
    exit 0
fi

result=$(echo $tmpresult | python3 -m json.tool 2>/dev/null | grep 'allow_in_this_country' | awk '{print $2}' | cut -f1 -d",")

if [[ "$result" == "true" ]]; then
    echo "Yes"
elif [[ "$result" == "false" ]]; then
    echo "No"
else
    echo "No"
fi
