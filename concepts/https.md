# HTTPS

> HTTP over TLS：用 TLS 加密的 HTTP，預設 port 443。

**分層**：[L7 應用層](./network-layers.md)：HTTP 跑在 TLS 之上，TLS 再跑在 TCP 之上

## 解決什麼問題

HTTP 是明文，同一個 Wi-Fi 上的人、經過的路由器都能看到內容，甚至插入廣告或惡意程式。HTTPS 把整個 HTTP 請求和回應包在 [TLS](./tls.md) 裡。

## 重點

| 項目 | HTTP | HTTPS |
|---|---|---|
| port | 80 | 443 |
| 加密 | 無 | TLS |
| 能看到什麼 | 全部內容 | 外人只看得到 IP、port，以及 SNI 裡的網域（URL 路徑和內容都加密） |
| 瀏覽器標示 | 「不安全」 | 正常顯示 |

- **加密的範圍**：路徑、query string、header、cookie、body 都加密；但 DNS 查詢和 SNI 預設是明文，所以別人還是知道你連到哪個網域（DoH 和 ECH 正在解決這點）。
- **HTTP 轉 HTTPS**：伺服器回 301 轉址到 https，再搭配 [HSTS](./hsts.md)，避免第一次連線被攔截。
- 現代瀏覽器的很多功能（Service Worker、定位、HTTP/2 實務上）都要求 HTTPS。

## 親手觀察

```bash
curl -I http://example.com     # 常會看到 301 轉到 https
curl -vI https://example.com 2>&1 | head -30
```

## 面試常問

- HTTP 和 HTTPS 的差別？
- 用了 HTTPS，別人還能知道什麼？
- HTTPS 會讓網站變慢嗎？（多一次 TLS 握手；但有 TLS 1.3、連線重用之後影響很小）

## 回到流程

[第 4 站：建立連線](../README.md#4-建立連線)
