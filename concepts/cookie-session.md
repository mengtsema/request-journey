# Cookie 與 Session

> 在無狀態的 HTTP 上記住「你是誰」：伺服器發一個識別碼，瀏覽器之後每次都帶回來。

**分層**：[L7 應用層](./network-layers.md)：HTTP header

## 解決什麼問題

[HTTP](./http.md) 是無狀態的，伺服器分不出這個請求和上一個是不是同一個人。登入後總不能每個請求都重新輸入密碼。

## 怎麼運作

1. 登入成功，伺服器建立一筆 **session**（存使用者 ID 等資料），回應：
   ```text
   Set-Cookie: session_id=abc123; HttpOnly; Secure; SameSite=Lax; Path=/; Max-Age=3600
   ```
2. 瀏覽器之後對這個網域的每個請求都自動帶上 `Cookie: session_id=abc123`。
3. 伺服器用 `abc123` 查出 session，知道是誰。

| Cookie 屬性 | 作用 |
|---|---|
| `HttpOnly` | JavaScript 讀不到，降低 XSS 偷 cookie 的風險 |
| `Secure` | 只在 HTTPS 傳送 |
| `SameSite` | 限制跨站請求時要不要帶 cookie，防 CSRF。`Strict` 最嚴；沒設定時 Chrome 等瀏覽器預設當作 `Lax`；`None` 必須搭配 `Secure` |
| `Domain`／`Path` | 哪些網域、路徑會帶這個 cookie |
| `Max-Age`／`Expires` | 有效期限；沒設就是關掉瀏覽器即失效 |

- **session 存哪裡**：多台伺服器時不能存在單台的記憶體（換一台就不認得），要集中存在 Redis 或資料庫，伺服器才能保持無狀態、水平擴充。
- **跟 [JWT](./jwt.md) 比較**：session 要查儲存、但可以隨時撤銷；JWT 不用查、但很難撤銷。

## 親手觀察

```bash
curl -c cookies.txt -b cookies.txt -i https://httpbin.org/cookies/set?demo=1 -L
```

開發者工具：Application（Chrome）或 Storage（Firefox）分頁看 cookie 和各個屬性。

## 面試常問

- Cookie 和 Session 的差別？（cookie 存在瀏覽器；session 存在伺服器，cookie 只放 session ID）
- 多台伺服器時，session 怎麼處理？（集中存放，或用 sticky session，但後者擴充性差）
- HttpOnly、Secure、SameSite 各防什麼？

## 回到流程

[第 5 站：送出 HTTP 請求](../README.md#5-送出-http-請求)
