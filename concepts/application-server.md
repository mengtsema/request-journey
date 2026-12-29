# 應用程式伺服器（Application Server）

> 執行商業邏輯的地方：收到請求、查資料、產生回應。

**分層**：系統架構，不屬於[網路分層](./network-layers.md)；對外透過 L7 的 HTTP 溝通

## 解決什麼問題

反向代理擅長轉送，但不懂業務邏輯。應用程式伺服器負責「這個請求要做什麼」：驗證身分、檢查權限、讀寫資料、組出回應。

## 請求在應用程式裡的路徑

```text
反向代理
  → 應用程式伺服器（管理 worker process／thread）
  → 框架：middleware（記錄 log、驗證身分、CSRF 檢查……）
  → 路由：依路徑找到對應的處理函式
  → 處理函式：商業邏輯、查快取、查資料庫
  → 組出回應 → middleware → 回傳
```

| 語言 | 應用程式伺服器 | 框架 |
|---|---|---|
| Python | Gunicorn、uWSGI（WSGI）、Uvicorn（ASGI） | Django、Flask、FastAPI |
| Node.js | 內建 | Express、NestJS |
| Go | 內建 `net/http` | Gin、Echo |
| Java | Tomcat、Netty | Spring Boot |

- **保持無狀態**：不要把 session、上傳檔案存在單台機器，才能隨時加減機器（見 [Cookie 與 Session](./cookie-session.md)）。
- **併發模型**：多 process、多 thread、或事件迴圈（async）。I/O 多的服務適合 async。
- **連線池**：資料庫連線建立很貴，用連線池重複使用。
- **逾時設定**：反向代理、應用程式、資料庫都要設逾時，而且外層要比內層長，否則會出現 [502、504](./http-status-codes.md)。

## 親手觀察

```bash
ss -tlnp            # 看哪些 process 在監聽哪些 port（例如 gunicorn 在 8000）
ps aux | grep -E 'gunicorn|uvicorn|node|java'
```

## 面試常問

- 為什麼應用程式前面還要放 nginx？
- 什麼是無狀態服務？為什麼重要？
- WSGI 和 ASGI 的差別？（同步 vs 非同步，ASGI 也支援 WebSocket）

## 回到流程

[第 8 站：應用程式處理](../README.md#8-應用程式處理)
