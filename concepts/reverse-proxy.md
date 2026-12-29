# 反向代理（Reverse Proxy）

> 站在伺服器前面、代替伺服器接收請求的中介，例如 nginx。

**分層**：[L7 應用層](./network-layers.md)

## 解決什麼問題

不想讓使用者直接連到應用程式：TLS 憑證、壓縮、靜態檔案、限流、分流這些共通的事，不需要每個應用程式各寫一次。反向代理把它們集中處理，也把後端藏起來。

## 正向代理 vs 反向代理

| | 正向代理（Forward Proxy） | 反向代理（Reverse Proxy） |
|---|---|---|
| 代表誰 | 用戶端 | 伺服器 |
| 誰知道它存在 | 用戶端要設定 | 用戶端不知道，以為連的就是網站 |
| 用途 | 翻牆、公司上網管控、隱藏用戶端 | 負載平衡、TLS 終止、快取、保護後端 |

## 常見工作

- **TLS 終止**：在這裡解密 HTTPS，後端只處理 HTTP。
- **依網域、路徑分流**：`api.example.com` 給 API 服務，`/static` 直接回檔案。
- **負載平衡**：把請求分給多個後端（見 [負載平衡器](./load-balancer.md)）。
- **壓縮**：gzip、brotli。
- **緩衝**：先把慢速用戶端的請求收完再交給後端，後端不會被慢連線卡住。
- **限流、擋惡意請求**。
- **加上轉送資訊**：`X-Forwarded-For`（使用者真實 IP）、`X-Forwarded-Proto`（原本是 http 還是 https）。

```nginx
server {
    listen 443 ssl;
    server_name example.com;

    location /static/ { root /var/www; }
    location / {
        proxy_pass http://app_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

## 親手觀察

```bash
curl -sI https://example.com | grep -i '^server'    # 常會看到 nginx、cloudflare 等
```

## 面試常問

- 正向代理和反向代理的差別？
- nginx 在架構裡通常負責什麼？
- 反向代理後面，應用程式怎麼知道使用者原本用的是 HTTPS？

## 回到流程

[第 7 站：進入伺服器](../README.md#7-進入伺服器)
