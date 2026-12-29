# HTTP 狀態碼（HTTP Status Codes）

> 伺服器用三位數字告訴用戶端：請求的結果是什麼。

**分層**：[L7 應用層](./network-layers.md)

## 五大類

| 類別 | 意思 |
|---|---|
| 1xx | 資訊（例如 101 切換到 WebSocket） |
| 2xx | 成功 |
| 3xx | 轉址，或要用快取 |
| 4xx | **用戶端**的錯 |
| 5xx | **伺服器端**的錯 |

## 必背的狀態碼

| 碼 | 名稱 | 什麼時候用 |
|---|---|---|
| 200 | OK | 成功 |
| 201 | Created | 成功建立資源（通常回應 POST） |
| 204 | No Content | 成功，但沒有內容要回（例如 DELETE） |
| 301 | Moved Permanently | 永久轉址，搜尋引擎會更新網址 |
| 302 | Found | 暫時轉址 |
| 304 | Not Modified | 資源沒變，用快取就好（見 [HTTP 快取](./http-cache.md)） |
| 307／308 | Temporary／Permanent Redirect | 轉址，而且**保留原本的方法和 body**（302、301 可能把 POST 改成 GET） |
| 400 | Bad Request | 請求格式錯誤、參數不合法 |
| 401 | Unauthorized | **沒有登入**，或登入憑證無效 |
| 403 | Forbidden | 有登入，但**沒有權限** |
| 404 | Not Found | 資源不存在 |
| 409 | Conflict | 跟目前狀態衝突（例如重複建立） |
| 429 | Too Many Requests | 被限流 |
| 500 | Internal Server Error | 伺服器程式出錯 |
| 502 | Bad Gateway | 代理或閘道從後端拿到**無效的回應**（後端掛了、連不上） |
| 503 | Service Unavailable | 暫時無法服務（維護中、過載） |
| 504 | Gateway Timeout | 代理或閘道**等後端回應逾時** |

## 親手觀察

```bash
curl -o /dev/null -s -w '%{http_code}\n' https://example.com
curl -I http://github.com            # 看 301 和 Location header
```

## 面試常問

- 401 和 403 的差別？
- 502 和 504 的差別？要從哪裡開始查？（502 看後端是否存活、有沒有正常回應；504 看後端為什麼慢、逾時設定）
- 301 和 302 的差別？307、308 又是為了什麼？

## 回到流程

[第 9 站：回傳回應](../README.md#9-回傳回應)
