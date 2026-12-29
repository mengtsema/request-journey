# request-journey

在瀏覽器輸入網址、按下 Enter，到畫面出現，中間發生了什麼事？

這是面試最常見的題目之一。這個 repo 把整條路徑畫成一張地圖：**README 是流程，每個專有名詞都連到 [`concepts/`](./concepts/) 底下的說明**。複習整體看這頁，被追問某個名詞就點進去。

> 適合：準備後端、網路、SRE 面試的快速複習。
> 流程參考《Computer Networking: A Top-Down Approach》第 6 章〈A Day in the Life of a Web Page Request〉，並補上 HTTPS、CDN、負載平衡與伺服器端架構。內容皆為重新整理的筆記，不是原書內容。

## 30 秒版本

電腦先透過 DHCP 拿到 IP，用 ARP 找到預設閘道。瀏覽器解析網址，用 DNS 把網域查成 IP；封包經過 NAT 和路由抵達伺服器。先用 TCP 三次握手、再用 TLS 握手建立加密連線，送出 HTTP 請求。請求先到 CDN，沒命中就經過負載平衡器和反向代理，交給應用程式；應用程式查快取、資料庫，產生回應。回應沿原路回到瀏覽器，瀏覽器解析 HTML、CSS、JavaScript，畫出頁面。

## 流程總覽

```mermaid
sequenceDiagram
    participant B as 瀏覽器
    participant D as DNS 解析器
    participant C as CDN
    participant L as 負載平衡器
    participant P as 反向代理
    participant A as 應用程式
    participant R as 快取
    participant DB as 資料庫

    B->>D: 查詢 example.com 的 IP
    D-->>B: 203.0.113.10
    B->>C: TCP 握手 + TLS 握手
    B->>C: HTTP 請求
    alt CDN 有快取
        C-->>B: 直接回應
    else 沒有快取
        C->>L: 轉給來源站
        L->>P: 選一台健康的機器
        P->>A: 轉給應用程式
        A->>R: 查快取
        R-->>A: 沒有命中
        A->>DB: 查資料庫
        DB-->>A: 資料
        A-->>P: HTTP 回應
        P-->>L: 回應
        L-->>C: 回應
        C-->>B: 回應（並視情況快取）
    end
    B->>B: 解析與畫面呈現
```

## 0. 連上網路

電腦剛接上網路時還沒有位址，先用 [DHCP](./concepts/dhcp.md) 廣播索取設定，拿到自己的 [IP](./concepts/ip.md)、子網路遮罩、預設閘道和 DNS 伺服器位址。

要把封包送出區域網路，得先交給預設閘道。但乙太網路傳送靠的是 MAC 位址，所以電腦用 [ARP](./concepts/arp.md) 問「閘道這個 IP 的 MAC 是多少」。

## 1. 輸入網址

瀏覽器拆解網址：協定（`https`）、網域（`example.com`）、路徑（`/products`）。

- 如果網域在 [HSTS](./concepts/hsts.md) 清單裡，就算輸入 `http://`，瀏覽器也會直接改用 `https://`。
- 先看瀏覽器自己的 [HTTP 快取](./concepts/http-cache.md)：資源還沒過期就直接用，後面的流程全部省掉。

## 2. 查詢 DNS

瀏覽器要知道 `example.com` 的 IP。依序查瀏覽器快取、作業系統快取（含 hosts 檔），都沒有就問 [DNS](./concepts/dns.md) 遞迴解析器。解析器從根伺服器、頂級網域伺服器問到權威伺服器，拿到 A 或 AAAA 紀錄後回傳，並依 TTL 快取。

DNS 查詢通常走 [UDP](./concepts/udp.md)，因為一問一答很短，不需要建立連線。

## 3. 封包怎麼走

封包從家裡的路由器出去時，[NAT](./concepts/nat.md) 會把私有 IP 換成公開 IP，並記下對應關係，回應才知道要送回哪台電腦。

接著在網際網路上靠 [路由](./concepts/routing.md) 一跳一跳轉送：同一個網路業者內部用 OSPF 這類協定找最短路徑，跨業者之間用 BGP 交換「哪些 IP 往哪裡走」。

## 4. 建立連線

1. [TCP](./concepts/tcp.md) 三次握手：SYN → SYN-ACK → ACK，確認雙方都能收發。
2. [TLS](./concepts/tls.md) 握手：驗證伺服器憑證、協商出加密金鑰。TLS 1.3 只要一個來回。完成後就是 [HTTPS](./concepts/https.md)。

如果雙方支援 HTTP/3，會改用 [QUIC](./concepts/quic.md)：它跑在 UDP 上，把傳輸和加密的握手合併，連線建立更快。

## 5. 送出 HTTP 請求

瀏覽器送出 [HTTP](./concepts/http.md) 請求：一行請求列（[方法](./concepts/http-methods.md)、路徑、版本）、一堆 header，有時還有 body。

- 登入狀態放在 [Cookie 與 Session](./concepts/cookie-session.md)，或 `Authorization` header 裡的 [JWT](./concepts/jwt.md)。
- 如果網頁的 JavaScript 要呼叫別的網域的 API，瀏覽器會先檢查 [CORS](./concepts/cors.md)，必要時先送一個 OPTIONS 預檢請求。

## 6. 經過 CDN

DNS 查到的 IP 常常是 [CDN](./concepts/cdn.md) 離你最近的節點，不是真正的伺服器。圖片、CSS、JavaScript 這類靜態資源，CDN 有快取就直接回應；沒有快取或是動態內容，才轉給來源站。CDN 也常順便擋掉 DDoS 和惡意請求。

## 7. 進入伺服器

1. [負載平衡器](./concepts/load-balancer.md) 從多台機器中挑一台健康的轉過去，避免單點故障。依它看得懂哪一層，分成 [L4 和 L7](./concepts/network-layers.md) 兩種。
2. [反向代理](./concepts/reverse-proxy.md)（例如 nginx）負責解密 TLS、依網域與路徑分流、壓縮，再轉給後面的應用程式。它會加上 `X-Forwarded-For`，讓應用程式知道使用者的真實 IP。

## 8. 應用程式處理

[應用程式伺服器](./concepts/application-server.md) 收到請求：依路徑找到對應的處理函式，經過驗證登入、檢查權限，執行商業邏輯。

- 先查 [快取](./concepts/cache.md)（例如 Redis），命中就不用查資料庫。
- 沒命中就查 [資料庫](./concepts/database.md)，結果寫回快取。
- 寄信、產生報表這類慢的工作，丟進 [訊息佇列](./concepts/message-queue.md) 交給背景程式，不讓使用者等。

## 9. 回傳回應

應用程式回傳 [HTTP 狀態碼](./concepts/http-status-codes.md)、header 和內容。header 裡的 `Cache-Control`、`ETag` 決定 [HTTP 快取](./concepts/http-cache.md) 怎麼存；內容通常用 gzip 或 brotli 壓縮。

回應沿著反向代理、負載平衡器、CDN 原路回去，經過 [NAT](./concepts/nat.md) 時再換回你的私有 IP。連線預設會保留（keep-alive），下一個請求不用重新握手。

## 10. 瀏覽器呈現

瀏覽器 [解析與呈現](./concepts/browser-rendering.md)：HTML 變成 DOM、CSS 變成 CSSOM，合成 render tree，計算版面、繪製到畫面。過程中遇到圖片、CSS、JavaScript，會再發出更多請求，每個請求都可能重複第 2 到第 9 站。

## 11. 時間花在哪

網站慢的時候，先找出慢在哪一站：

```bash
./labs/measure.sh https://example.com
```

它用 `curl` 量出 DNS、TCP、TLS、等待伺服器（TTFB）、下載各花多少時間。見 [labs/](./labs/README.md)。

| 慢在哪 | 可能原因 |
|---|---|
| DNS | 解析器慢、TTL 太短、沒有快取 |
| TCP 連線 | 距離遠、網路壅塞、封包遺失重傳 |
| TLS | 憑證鏈太長、沒有連線重用 |
| TTFB（等伺服器） | 應用程式慢、資料庫查詢慢、快取沒命中 |
| 下載 | 檔案太大、沒有壓縮、頻寬不足 |

## 分層對照

用[網路分層](./concepts/network-layers.md)的角度看整條路徑。本 repo 採用 TCP/IP 五層模型，並標上業界習慣的 OSI 編號（L2、L4、L7）。

| 層 | 概念 | 出現在第幾站 |
|---|---|---|
| L2 資料鏈結層 | [ARP](./concepts/arp.md)（⚠️ 常被稱為 L2.5） | 0 |
| L3 網路層 | [IP](./concepts/ip.md)、[路由](./concepts/routing.md) | 0、3 |
| L3／L4 | [NAT](./concepts/nat.md) | 3、9 |
| L4 傳輸層 | [TCP](./concepts/tcp.md)、[UDP](./concepts/udp.md)、[QUIC](./concepts/quic.md)（⚠️ 實作在 UDP 之上） | 2、4 |
| L4 和 L7 之間 | [TLS](./concepts/tls.md)（⚠️ 分層有爭議） | 4 |
| L7 應用層 | [DHCP](./concepts/dhcp.md)、[DNS](./concepts/dns.md)、[HTTP](./concepts/http.md)、[HTTPS](./concepts/https.md)、[HSTS](./concepts/hsts.md)、[方法](./concepts/http-methods.md)、[狀態碼](./concepts/http-status-codes.md)、[HTTP 快取](./concepts/http-cache.md)、[Cookie 與 Session](./concepts/cookie-session.md)、[JWT](./concepts/jwt.md)、[CORS](./concepts/cors.md) | 0、1、2、4、5、9 |
| L4 或 L7（依類型） | [負載平衡器](./concepts/load-balancer.md)、[CDN](./concepts/cdn.md)、[反向代理](./concepts/reverse-proxy.md)（L7） | 6、7 |
| 系統架構（不屬於網路分層） | [應用程式伺服器](./concepts/application-server.md)、[快取](./concepts/cache.md)、[資料庫](./concepts/database.md)、[訊息佇列](./concepts/message-queue.md)、[瀏覽器呈現](./concepts/browser-rendering.md) | 8、10 |

標 ⚠️ 的分層本身有爭議，面試時把原因講出來更加分，見[網路分層](./concepts/network-layers.md#分層有爭議的概念)。

## 概念索引

| 分類 | 概念 |
|---|---|
| 基礎 | [網路分層（OSI 與 TCP/IP）](./concepts/network-layers.md) |
| 連上網路 | [DHCP](./concepts/dhcp.md)、[ARP](./concepts/arp.md)、[IP](./concepts/ip.md)、[NAT](./concepts/nat.md) |
| 名稱解析與路由 | [DNS](./concepts/dns.md)、[路由](./concepts/routing.md) |
| 傳輸 | [TCP](./concepts/tcp.md)、[UDP](./concepts/udp.md)、[QUIC](./concepts/quic.md) |
| 安全 | [TLS](./concepts/tls.md)、[HTTPS](./concepts/https.md)、[HSTS](./concepts/hsts.md) |
| HTTP | [HTTP](./concepts/http.md)、[方法](./concepts/http-methods.md)、[狀態碼](./concepts/http-status-codes.md)、[HTTP 快取](./concepts/http-cache.md)、[Cookie 與 Session](./concepts/cookie-session.md)、[JWT](./concepts/jwt.md)、[CORS](./concepts/cors.md) |
| 邊緣與入口 | [CDN](./concepts/cdn.md)、[負載平衡器](./concepts/load-balancer.md)、[反向代理](./concepts/reverse-proxy.md) |
| 伺服器端 | [應用程式伺服器](./concepts/application-server.md)、[快取](./concepts/cache.md)、[資料庫](./concepts/database.md)、[訊息佇列](./concepts/message-queue.md) |
| 瀏覽器 | [解析與呈現](./concepts/browser-rendering.md) |

## 參考

- James F. Kurose, Keith W. Ross,《Computer Networking: A Top-Down Approach》，第 6 章 6.7 節〈Retrospective: A Day in the Life of a Web Page Request〉
- [se-job：系統設計筆記](https://github.com/mengtsema/se-job/tree/main/interview/system_design)、[網路筆記](https://github.com/mengtsema/se-job/tree/main/interview/network)
- [MDN Web Docs：HTTP](https://developer.mozilla.org/zh-TW/docs/Web/HTTP)
