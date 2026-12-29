#!/usr/bin/env bash
# 量測一個 HTTPS 請求在各階段花了多少時間。
# 用法：./labs/measure.sh https://example.com [次數]
set -euo pipefail

url="${1:-}"
count="${2:-1}"
if [[ -z "$url" ]]; then
  echo "用法：$0 <網址> [次數]" >&2
  exit 1
fi

# curl 回報的是「從開始到某個時間點」的累計秒數，下面再換算成每個階段的長度
format='%{time_namelookup} %{time_connect} %{time_appconnect} %{time_starttransfer} %{time_total} %{remote_ip} %{http_version} %{http_code} %{size_download}\n'

printf '%-6s %8s %8s %8s %8s %8s %8s  %-16s %-5s %-4s\n' \
  "次數" "DNS" "TCP" "TLS" "TTFB" "下載" "總計" "IP" "HTTP" "狀態"

for ((i = 1; i <= count; i++)); do
  curl -s -o /dev/null -w "$format" "$url" | awk -v n="$i" '{
    dns = $1; tcp = $2 - $1; tls = ($3 > 0) ? $3 - $2 : 0
    start = ($3 > 0) ? $3 : $2
    ttfb = $4 - start; dl = $5 - $4
    printf "%-8s %6.0fms %6.0fms %6.0fms %6.0fms %6.0fms %6.0fms  %-16s %-5s %-4s\n",
      n, dns*1000, tcp*1000, tls*1000, ttfb*1000, dl*1000, $5*1000, $6, $7, $8
  }'
done

cat <<'NOTE'

DNS   查詢網域名稱
TCP   三次握手
TLS   TLS 握手（http:// 時為 0）
TTFB  送出請求到收到第一個 byte：主要是伺服器處理時間，加上一個網路來回
下載  收完整個回應的時間
NOTE
