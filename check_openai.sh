#!/bin/bash
# ChatGPT 地区检测 (参考 xykt/RegionRestrictionCheck)
UA_Browser="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"
UA_SecCHUA='"Chromium";v="124", "Google Chrome";v="124", "Not-A.Brand";v="99"'

tmpresult1=$(curl -sS --max-time 10 'https://api.openai.com/compliance/cookie_requirements' \
    --user-agent "${UA_Browser}" \
    -H 'authority: api.openai.com' \
    -H 'accept: */*' \
    -H 'accept-language: zh-CN,zh;q=0.9' \
    -H 'authorization: Bearer null' \
    -H 'content-type: application/json' \
    -H 'origin: https://platform.openai.com' \
    -H 'referer: https://platform.openai.com/' \
    -H "sec-ch-ua: ${UA_SecCHUA}" \
    -H 'sec-ch-ua-mobile: ?0' \
    -H 'sec-ch-ua-platform: "Windows"' \
    -H 'sec-fetch-dest: empty' \
    -H 'sec-fetch-mode: cors' \
    -H 'sec-fetch-site: same-site' 2>&1)

tmpresult2=$(curl -sS --max-time 10 'https://ios.chat.openai.com/' \
    -H 'authority: ios.chat.openai.com' \
    -H 'accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7' \
    -H 'accept-language: zh-CN,zh;q=0.9' \
    -H "sec-ch-ua: ${UA_SecCHUA}" \
    -H 'sec-ch-ua-mobile: ?0' \
    -H 'sec-ch-ua-platform: "Windows"' \
    -H 'sec-fetch-dest: document' \
    -H 'sec-fetch-mode: navigate' \
    -H 'sec-fetch-site: none' \
    -H 'sec-fetch-user: ?1' \
    -H 'upgrade-insecure-requests: 1' 2>&1)

result1=$(echo $tmpresult1 | grep unsupported_country)
result2=$(echo $tmpresult2 | grep VPN)

# 额外验证 chatgpt.com favicon
if [ -n "$result1" ]; then
    code=$(curl -o /dev/null -sS --max-time 10 \
        'https://chatgpt.com/favicon.ico' \
        -H 'accept: image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8' \
        -H 'authority: chatgpt.com' \
        -H 'origin: https://chatgpt.com' \
        -H 'referer: https://chatgpt.com/' \
        -H 'user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36 Edg/119.0.0.0' \
        -w "%{http_code}" 2>&1)
    [[ "$code" != "403" ]] && result1=""
fi

if [ -z "$result2" ] && [ -z "$result1" ] && [[ "$tmpresult1" != "curl"* ]] && [[ "$tmpresult2" != "curl"* ]]; then
    echo "Yes"
elif [ -n "$result2" ] && [ -n "$result1" ]; then
    echo "No"
elif [ -z "$result1" ] && [ -n "$result2" ] && [[ "$tmpresult1" != "curl"* ]]; then
    echo "Yes"
elif [ -n "$result1" ] && [ -z "$result2" ]; then
    echo "Yes"
elif [[ "$tmpresult1" == "curl"* ]] && [ -n "$result2" ]; then
    echo "No"
else
    echo "No"
fi