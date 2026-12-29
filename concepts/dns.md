# DNS（Domain Name System）

> 把好記的網域名稱（`example.com`）查成電腦用的 IP 位址。

**分層**：[L7 應用層](./network-layers.md)，跑在 UDP／TCP 53 上

## 解決什麼問題

人記不住 IP，伺服器的 IP 也可能換。DNS 是一個分散在全世界的階層式資料庫，讓網域名稱和 IP 分開管理，換 IP 時只要改 DNS 紀錄。

## 怎麼運作

1. 瀏覽器快取 → 作業系統快取（含 `/etc/hosts`）→ 都沒有就問**遞迴解析器**（通常是 ISP，或 `8.8.8.8`、`1.1.1.1`）。
2. 解析器替你一路往下問（**迭代查詢**）：
   - **根伺服器**：「`.com` 歸誰管？」
   - **頂級網域（TLD）伺服器**：「`example.com` 歸誰管？」
   - **權威伺服器**：「`example.com` 的 IP 是 `203.0.113.10`」
3. 解析器把答案回給你，並依 **TTL** 快取一段時間。

- 預設走 **UDP port 53**；回應太大或區域傳送（zone transfer）時改用 TCP。
- **DoH／DoT**：把 DNS 查詢包在 HTTPS 或 TLS 裡，避免被竊聽、竄改。
- 查不到的結果也會被快取（negative caching）。

## 紀錄類型

| 類型 | 用途 | 例子 |
|---|---|---|
| **A** | 網域 → IPv4 | `example.com → 203.0.113.10` |
| **AAAA** | 網域 → IPv6 | `example.com → 2001:db8::1` |
| **CNAME** | 別名，指向另一個網域 | `www.example.com → example.com` |
| **MX** | 收信的郵件伺服器（附優先順序） | `example.com → 10 mail.example.com` |
| **NS** | 這個網域由哪台權威伺服器負責 | `example.com → ns1.example.net` |
| **TXT** | 任意文字，常用來驗證網域、設定 SPF、DKIM | `"v=spf1 include:_spf.google.com ~all"` |
| **SOA** | 這個區域的管理資訊（序號、更新間隔） | — |
| **PTR** | 反查：IP → 網域 | `10.113.0.203.in-addr.arpa → example.com` |
| **SRV** | 服務的主機和 port | `_sip._tcp.example.com` |
| **CAA** | 限定哪些憑證機構可以替這個網域發憑證 | `0 issue "letsencrypt.org"` |

**CNAME 的限制**：網域根（`example.com` 本身）不能設 CNAME，因為根必須有 SOA、NS 紀錄，而 CNAME 不能跟其他紀錄並存。很多 DNS 服務提供 ALIAS 或 CNAME flattening 來解決。

## 親手觀察

```bash
dig example.com              # 查 A 紀錄，看 ANSWER 和 TTL
dig example.com AAAA
dig example.com MX
dig +trace example.com       # 從根伺服器一路查下來，看到完整的查詢過程
dig @1.1.1.1 example.com     # 指定解析器
dig -x 8.8.8.8               # 反查
nslookup example.com
```

## 面試常問

- 輸入網址到拿到 IP，DNS 經過哪些步驟？
- 遞迴查詢和迭代查詢的差別？
- A 和 CNAME 的差別？為什麼網域根不能設 CNAME？
- TTL 設太長或太短會怎樣？（太長：換 IP 時生效慢；太短：查詢變多、變慢）
- DNS 為什麼主要用 UDP？

## 回到流程

[第 2 站：查詢 DNS](../README.md#2-查詢-dns)
