# HTTP 快取（HTTP Cache）

> 把回應存在瀏覽器或 CDN，下次直接使用，或只確認有沒有更新。

**分層**：[L7 應用層](./network-layers.md)：HTTP header

## 解決什麼問題

同一張圖片、同一份 CSS 每次都重新下載，既慢又浪費頻寬。HTTP 快取讓伺服器用 header 告訴瀏覽器和 [CDN](./cdn.md)：這個回應可以存多久、過期後怎麼確認。

## 兩種機制

**1. 強快取：還沒過期就直接用，完全不發請求**

```text
Cache-Control: max-age=31536000, immutable
```

| 指令 | 意思 |
|---|---|
| `max-age=N` | N 秒內直接用快取 |
| `s-maxage=N` | 只給共享快取（CDN）的時間 |
| `public`／`private` | 可以被 CDN 存／只能存在使用者的瀏覽器（例如個人資料） |
| `no-cache` | **可以存**，但每次使用前都要先向伺服器確認 |
| `no-store` | 完全不能存（例如網銀頁面） |
| `immutable` | 內容永遠不會變，過期前連確認都不用 |

**2. 協商快取：過期了，問伺服器「有沒有變」**

| 伺服器給的 | 瀏覽器下次帶上 | 沒變就回 |
|---|---|---|
| `ETag: "abc123"`（內容的指紋） | `If-None-Match: "abc123"` | `304 Not Modified`，沒有 body |
| `Last-Modified: <時間>` | `If-Modified-Since: <時間>` | `304 Not Modified` |

ETag 比 Last-Modified 精確（時間只到秒、內容沒變但時間可能變）。

- **Vary**：例如 `Vary: Accept-Encoding`，表示要依這個 header 分開存，避免把 gzip 版本給不支援的用戶端。
- **常見做法**：HTML 用 `no-cache`（每次確認），JS、CSS 檔名加上內容雜湊（`app.3f9a2c.js`）並設一年的 `max-age` ＋ `immutable`。改版時檔名變了，自然拿到新版。

## 親手觀察

```bash
curl -sI https://example.com | grep -iE 'cache-control|etag|last-modified|age'
curl -sI -H 'If-None-Match: "<上面拿到的 ETag>"' https://example.com   # 看是否回 304
```

開發者工具的 Network 分頁，Size 欄會顯示 `(disk cache)`、`(memory cache)` 或 304。

## 面試常問

- 強快取和協商快取的差別？
- `no-cache` 和 `no-store` 的差別？（最常被問倒的一題）
- 網站改版後，怎麼確保使用者拿到新的 JS？（檔名加雜湊）

## 回到流程

[第 1 站：輸入網址](../README.md#1-輸入網址)、[第 9 站：回傳回應](../README.md#9-回傳回應)
