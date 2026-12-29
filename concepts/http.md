# HTTP（HyperText Transfer Protocol）

> 瀏覽器和伺服器之間的請求、回應協定，Web 的基礎。

**分層**：[L7 應用層](./network-layers.md)

## 解決什麼問題

定義用戶端怎麼要資源、伺服器怎麼回應，讓任何瀏覽器都能跟任何網站溝通。HTTP 是**無狀態**的：每個請求獨立，伺服器不記得上一個請求，登入狀態要靠 [Cookie 與 Session](./cookie-session.md) 或 [JWT](./jwt.md)。

## 請求與回應長什麼樣

```text
GET /products?page=2 HTTP/1.1          ← 請求列：方法、路徑、版本
Host: example.com                      ← header
User-Agent: Mozilla/5.0
Accept: text/html
Cookie: session_id=abc123
                                       ← 空行，之後是 body（GET 通常沒有）

HTTP/1.1 200 OK                        ← 狀態列：版本、狀態碼
Content-Type: text/html; charset=utf-8
Content-Length: 1234
Cache-Control: max-age=60

<!doctype html>...                     ← body
```

詳見 [方法](./http-methods.md)、[狀態碼](./http-status-codes.md)、[HTTP 快取](./http-cache.md)。

## 版本差異

| 版本 | 傳輸 | 重點 | 問題 |
|---|---|---|---|
| HTTP/1.1 | TCP | 文字格式；keep-alive 重用連線 | 一條連線同時只能處理一個請求，瀏覽器只好對同一個網域開約 6 條連線 |
| HTTP/2 | TCP | 二進位格式；**多工**：一條連線同時跑多個請求；header 壓縮（HPACK） | TCP 掉一個封包，所有請求一起等（TCP 層的隊頭阻塞） |
| HTTP/3 | [QUIC](./quic.md)（UDP） | 每個請求獨立串流；握手更快；換網路不斷線 | 有些網路環境會擋 UDP，需要退回 HTTP/2 |

## 親手觀察

```bash
curl -v https://example.com          # 看完整的請求和回應 header
curl -sI --http2 https://example.com | head -1
```

瀏覽器開發者工具的 Network 分頁可以看到每個請求的 header 和使用的版本。

## 面試常問

- HTTP 為什麼是無狀態的？要怎麼記住登入狀態？
- HTTP/1.1、2、3 的差別？
- 什麼是隊頭阻塞？HTTP/2 和 HTTP/3 各自怎麼處理？

## 回到流程

[第 5 站：送出 HTTP 請求](../README.md#5-送出-http-請求)
