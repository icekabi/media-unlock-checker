#!/bin/bash
# JavDB 可访问性检测
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"

result=$(curl --user-agent "${UA_Browser}" -fsL --write-out %{http_code} --output /dev/null --max-time 10 "https://javdb.com/" 2>&1)

case "$result" in
    '000')
        echo "No"
        ;;
    '200')
        echo "Yes"
        ;;
    '403')
        echo "No"
        ;;
    '301'|'302')
        echo "Yes"
        ;;
    *)
        echo "No"
        ;;
esac
