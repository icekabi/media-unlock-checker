#!/bin/bash
# Meta AI 地区检测 (参考 lmc999/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

tmpresult=$(curl --user-agent "${UA_Browser}" -sL --max-time 10 'https://www.meta.ai/' \
    -H 'accept: */*;q=0.8,application/signed-exchange;v=b3;q=0.7' \
    -H 'accept-language: en-US,en;q=0.9' \
    -H 'sec-fetch-dest: document' \
    -H 'sec-fetch-mode: navigate' \
    -H 'sec-fetch-site: none' \
    -H 'sec-fetch-user: ?1' \
    -H 'upgrade-insecure-requests: 1' 2>&1)

if [ -z "$tmpresult" ]; then
    echo "No"
    exit 0
fi

isBlocked=$(echo "$tmpresult" | grep -i 'AbraGeoBlockedErrorRoot')
isOK=$(echo "$tmpresult" | grep -i 'KadabraRootContainer')

if [ -z "$isBlocked" ] && [ -z "$isOK" ]; then
    echo "No"
    exit 0
fi

if [ -n "$isBlocked" ]; then
    echo "No"
    exit 0
fi

if [ -n "$isOK" ]; then
    echo "Yes"
    exit 0
fi

echo "No"
