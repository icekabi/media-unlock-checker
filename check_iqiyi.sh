#!/bin/bash
# iQiyi Oversea Region 检测 (参考 xykt/RegionRestrictionCheck)

curl -s -I --max-time 10 "https://www.iq.com/" >~/iqiyi 2>&1

if [ $? -eq 1 ]; then
    echo "No"
    rm -f ~/iqiyi
    exit 0
fi

result=$(cat ~/iqiyi | grep 'mod=' | awk '{print $2}' | cut -f2 -d'=' | cut -f1 -d';')
rm -f ~/iqiyi >/dev/null 2>&1

if [ -n "$result" ]; then
    echo "Yes"
else
    echo "No"
fi
