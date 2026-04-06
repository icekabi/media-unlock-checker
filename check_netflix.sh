#!/bin/bash
# Netflix 地区检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

result1=$(curl --user-agent "${UA_Browser}" -fsL -X GET --max-time 10 --tlsv1.3 "https://www.netflix.com/title/81280792" 2>&1)
result2=$(curl --user-agent "${UA_Browser}" -fsL -X GET --max-time 10 --tlsv1.3 "https://www.netflix.com/title/70143836" 2>&1)

if [ -z "${result1}" ] || [ -z "${result2}" ]; then
    echo "No"
    exit 0
fi

check1=$(echo ${result1} | grep 'Oh no!')
check2=$(echo ${result2} | grep 'Oh no!')

if [ -n "${check1}" ] && [ -n "${check2}" ]; then
    # Originals Only
    echo "No"
    exit 0
fi

if [ -z "${check1}" ] || [ -z "${check2}" ]; then
    echo "Yes"
    exit 0
fi

echo "No"
