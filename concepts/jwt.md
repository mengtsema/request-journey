# JWT（JSON Web Token）

> 把使用者資訊和簽章打包成一個字串，伺服器驗簽章就知道是誰，不用查資料庫。

**分層**：[L7 應用層](./network-layers.md)：放在 HTTP header

## 解決什麼問題

用 session 時，每個請求都要查一次 session 儲存。服務很多、跨網域、或是給手機 app 用的 API，需要一種**自己帶著身分資訊**的憑證。

## 長什麼樣

```text
xxxxx.yyyyy.zzzzz
header.payload.signature（各段都是 Base64URL 編碼）
```

| 部分 | 內容 |
|---|---|
| header | 演算法，例如 `{"alg":"HS256","typ":"JWT"}` |
| payload | 宣告（claims），例如 `{"sub":"42","exp":1767225600,"role":"admin"}` |
| signature | 用密鑰對前兩段簽章，防止被竄改 |

- **只有簽章，沒有加密**：payload 任何人都能解開來看，**不要放密碼或個資**。
- 用法：放在 `Authorization: Bearer <token>` header。

## 優缺點

| 優點 | 缺點 |
|---|---|
| 伺服器不用存狀態，好擴充 | **很難撤銷**：簽出去就一直有效到過期 |
| 跨服務、跨網域方便 | token 比 session ID 大，每個請求都要帶 |
| 適合手機 app、服務之間呼叫 | 存在 localStorage 怕 XSS，存在 cookie 要防 CSRF |

**常見做法**：access token 設很短的效期（例如 15 分鐘），搭配長效期的 refresh token 換新；需要強制登出時，維護一份黑名單。

**常見的安全問題**：接受 `alg: none`、HS256 和 RS256 混用導致用公鑰驗簽，所以伺服器要**寫死允許的演算法**。

## 親手觀察

```bash
# 解開 payload（JWT 用 Base64URL，可能需要補 = 號）
echo 'eyJzdWIiOiI0MiIsInJvbGUiOiJhZG1pbiJ9' | base64 -d
```

## 面試常問

- JWT 和 session 的差別？各適合什麼場景？
- JWT 被偷了怎麼辦？怎麼撤銷？
- payload 是加密的嗎？

## 回到流程

[第 5 站：送出 HTTP 請求](../README.md#5-送出-http-請求)
