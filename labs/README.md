# labs

親手量測，把流程裡的每一站變成看得到的數字。

## measure.sh：時間花在哪

```bash
./labs/measure.sh https://example.com      # 量一次
./labs/measure.sh https://example.com 5    # 連續量 5 次，比較第一次和之後的差別
```

用 `curl -w` 取得各階段的時間點，換算成：

| 欄位 | 對應的站 | 意思 |
|---|---|---|
| DNS | [第 2 站](../README.md#2-查詢-dns) | 查詢網域名稱 |
| TCP | [第 4 站](../README.md#4-建立連線) | 三次握手，大約等於一個網路來回 |
| TLS | [第 4 站](../README.md#4-建立連線) | TLS 握手 |
| TTFB | [第 5～9 站](../README.md#8-應用程式處理) | 送出請求到收到第一個 byte，主要是伺服器處理時間 |
| 下載 | [第 9 站](../README.md#9-回傳回應) | 收完整個回應 |

**可以試試看**

- 連續量 5 次：第二次之後 DNS 通常趨近 0，因為作業系統或解析器有快取（每次 curl 都是新連線，所以 TCP、TLS 每次都會重來）。
- 比較近的網站和遠的網站：TCP 的時間大約就是到伺服器的來回時間。
- 比較有 CDN 和沒有 CDN 的網站：有 CDN 的 TTFB 通常短很多。

## 其他常用指令

| 想看 | 指令 | 概念 |
|---|---|---|
| DNS 完整查詢過程 | `dig +trace example.com` | [DNS](../concepts/dns.md) |
| 封包經過哪些路由器 | `mtr example.com` | [路由](../concepts/routing.md) |
| TLS 憑證鏈 | `openssl s_client -connect example.com:443 -servername example.com` | [TLS](../concepts/tls.md) |
| 完整的 HTTP 請求與回應 | `curl -v https://example.com` | [HTTP](../concepts/http.md) |
| TCP 連線狀態 | `ss -tan` | [TCP](../concepts/tcp.md) |
| 快取相關 header | `curl -sI https://example.com` | [HTTP 快取](../concepts/http-cache.md) |
