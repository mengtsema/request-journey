# CORS（Cross-Origin Resource Sharing）

> 瀏覽器的安全機制：網頁的 JavaScript 要讀取**別的來源**的資料時，必須經過對方伺服器同意。

**分層**：[L7 應用層](./network-layers.md)：HTTP header，由瀏覽器執行

## 解決什麼問題

瀏覽器有**同源政策**：`https://a.com` 的 JavaScript 不能讀 `https://b.com` 的回應，否則惡意網站可以帶著你的 cookie 讀你的銀行資料。但前後端分開部署很常見（`app.example.com` 呼叫 `api.example.com`），CORS 讓伺服器明確宣告「哪些來源可以讀我」。

**同源**的定義：協定、網域、port **三者都相同**。`https://example.com` 和 `https://api.example.com` 就不同源。

## 怎麼運作

**簡單請求**（GET、POST 加上簡單的 header）：直接送出，瀏覽器看回應的 header 決定要不要讓 JavaScript 讀。

**預檢請求（preflight）**：用了 PUT、DELETE、自訂 header、`Content-Type: application/json` 等，瀏覽器會先送：

```text
OPTIONS /orders
Origin: https://app.example.com
Access-Control-Request-Method: PUT
Access-Control-Request-Headers: Content-Type, Authorization
```

伺服器同意就回：

```text
Access-Control-Allow-Origin: https://app.example.com
Access-Control-Allow-Methods: GET, POST, PUT
Access-Control-Allow-Headers: Content-Type, Authorization
Access-Control-Max-Age: 600
```

- 要帶 cookie：前端設定 `credentials: 'include'`，伺服器回 `Access-Control-Allow-Credentials: true`，而且 **Allow-Origin 不能是 `*`**。
- **CORS 只在瀏覽器裡生效**：curl、後端服務之間呼叫不受影響，所以它不能取代 API 的驗證和授權。

## 親手觀察

```bash
curl -i -X OPTIONS https://api.github.com \
  -H 'Origin: https://example.com' \
  -H 'Access-Control-Request-Method: GET'
```

## 面試常問

- 什麼是同源？CORS 解決什麼問題？
- 什麼時候會有預檢請求？
- 為什麼用 Postman 呼叫成功，瀏覽器卻被擋？（CORS 是瀏覽器在擋，不是伺服器拒絕）

## 回到流程

[第 5 站：送出 HTTP 請求](../README.md#5-送出-http-請求)
