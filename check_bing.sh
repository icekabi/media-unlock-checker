#!/bin/bash
# Bing Region 检测 (参考 xykt/RegionRestrictionCheck)

tmpresult=$(curl -s --max-time 10 "https://www.bing.com/search?q=curl" 2>&1)

if [ -z "$tmpresult" ]; then
    echo "No"
    exit 0
fi

isCN=$(echo $tmpresult | grep 'cn.bing.com')
Region=$(echo $tmpresult | sed -n 's/.*Region:"\([^"]*\)".*/\1/p')

if [ -n "$isCN" ]; then
    echo "No"
else
    if [ -n "$Region" ]; then
        echo "Yes"
    else
        echo "Yes"
    fi
fi
