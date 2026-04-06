#!/bin/bash
# Disney+ 地区检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"
Media_Cookie=$(curl -s --retry 3 --max-time 10 "https://raw.githubusercontent.com/xykt/RegionRestrictionCheck/main/cookies")

# Step1: 获取设备 assertion
PreAssertion=$(curl --user-agent "${UA_Browser}" -s --max-time 10 -X POST \
    "https://disney.api.edge.bamgrid.com/devices" \
    -H "authorization: Bearer ZGlzbmV5JmJyb3dzZXImMS4wLjA.Cu56AgSfBTDag5NiRA81oLHkDZfu5L3CKadnefEAY84" \
    -H "content-type: application/json; charset=UTF-8" \
    -d '{"deviceFamily":"browser","applicationRuntime":"chrome","deviceProfile":"windows","attributes":{}}' 2>&1)

if [[ "$PreAssertion" == "curl"* ]]; then
    echo "No"
    exit 0
fi

is403=$(echo "$PreAssertion" | grep '403 ERROR')
if [ -n "$is403" ]; then
    echo "No"
    exit 0
fi

assertion=$(echo $PreAssertion | python3 -m json.tool 2>/dev/null | grep assertion | cut -f4 -d'"')
if [ -z "$assertion" ]; then
    echo "No"
    exit 0
fi

# Step2: 获取 token
PreDisneyCookie=$(echo "$Media_Cookie" | sed -n '1p')
disneycookie=$(echo $PreDisneyCookie | sed "s/DISNEYASSERTION/${assertion}/g")
TokenContent=$(curl --user-agent "${UA_Browser}" -s --max-time 10 -X POST \
    "https://disney.api.edge.bamgrid.com/token" \
    -H "authorization: Bearer ZGlzbmV5JmJyb3dzZXImMS4wLjA.Cu56AgSfBTDag5NiRA81oLHkDZfu5L3CKadnefEAY84" \
    -d "$disneycookie" 2>&1)

isBanned=$(echo $TokenContent | python3 -m json.tool 2>/dev/null | grep 'forbidden-location')
is403=$(echo $TokenContent | grep '403 ERROR')
if [ -n "$isBanned" ] || [ -n "$is403" ]; then
    echo "No"
    exit 0
fi

# Step3: 查询区域
fakecontent=$(echo "$Media_Cookie" | sed -n '8p')
refreshToken=$(echo $TokenContent | python3 -m json.tool 2>/dev/null | grep 'refresh_token' | awk '{print $2}' | cut -f2 -d'"')
disneycontent=$(echo $fakecontent | sed "s/ILOVEDISNEY/${refreshToken}/g")
tmpresult=$(curl --user-agent "${UA_Browser}" -X POST -sSL --max-time 10 \
    "https://disney.api.edge.bamgrid.com/graph/v1/device/graphql" \
    -H "authorization: ZGlzbmV5JmJyb3dzZXImMS4wLjA.Cu56AgSfBTDag5NiRA81oLHkDZfu5L3CKadnefEAY84" \
    -d "$disneycontent" 2>&1)

previewcheck=$(curl -s -o /dev/null -L --max-time 10 -w '%{url_effective}\n' "https://disneyplus.com" | grep preview)
isUnavailable=$(echo $previewcheck | grep 'unavailable')
region=$(echo $tmpresult | python3 -m json.tool 2>/dev/null | grep 'countryCode' | cut -f4 -d'"')
inSupportedLocation=$(echo $tmpresult | python3 -m json.tool 2>/dev/null | grep 'inSupportedLocation' | awk '{print $2}' | cut -f1 -d',')

if [[ "$region" == "JP" ]]; then
    echo "Yes"
elif [ -n "$region" ] && [ -n "$isUnavailable" ]; then
    echo "No"
elif [ -n "$region" ] && [[ "$inSupportedLocation" == "true" ]]; then
    echo "Yes"
elif [ -z "$region" ]; then
    echo "No"
else
    echo "No"
fi
