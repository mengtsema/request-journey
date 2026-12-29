# HTTP 方法（HTTP Methods）

> 告訴伺服器「要對這個資源做什麼」。

**分層**：[L7 應用層](./network-layers.md)

## 常見方法

| 方法 | 用途 | 安全 | 冪等 | 有 body |
|---|---|---|---|---|
| GET | 取得資源 | ✅ | ✅ | 通常沒有 |
| HEAD | 同 GET，但只回 header | ✅ | ✅ | 沒有 |
| OPTIONS | 查詢支援哪些方法；CORS 預檢 | ✅ | ✅ | 沒有 |
| POST | 新增資源、送出表單、觸發動作 | ❌ | ❌ | 有 |
| PUT | **整個取代**資源（不存在就建立） | ❌ | ✅ | 有 |
| PATCH | **部分修改**資源 | ❌ | 不一定 | 有 |
| DELETE | 刪除資源 | ❌ | ✅ | 通常沒有 |

- **安全（safe）**：不會改變伺服器上的資料。
- **冪等（idempotent）**：同一個請求做一次和做很多次，結果相同。例如 `DELETE /orders/1` 刪兩次，訂單一樣是被刪掉。
- 冪等很重要，因為網路逾時時用戶端會**重試**：冪等的請求可以放心重試，POST 重試可能下兩張訂單。
- 讓 POST 也能安全重試：用戶端帶一個 **Idempotency-Key**，伺服器記住處理過的 key。

## RESTful 的對應

| 動作 | 請求 |
|---|---|
| 列出訂單 | `GET /orders` |
| 查一筆訂單 | `GET /orders/42` |
| 建立訂單 | `POST /orders` |
| 修改訂單狀態 | `PATCH /orders/42` |
| 刪除訂單 | `DELETE /orders/42` |

## 親手觀察

```bash
curl -X OPTIONS -i https://example.com
curl -X POST -H 'Content-Type: application/json' -d '{"name":"test"}' https://httpbin.org/post
```

## 面試常問

- GET 和 POST 的差別？（語意、冪等、能不能被快取；不是「POST 比較安全」，兩者都要靠 HTTPS 加密）
- PUT 和 PATCH 的差別？
- 什麼是冪等？為什麼重要？POST 要怎麼做到可以安全重試？

## 回到流程

[第 5 站：送出 HTTP 請求](../README.md#5-送出-http-請求)
