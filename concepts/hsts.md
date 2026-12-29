# HSTS（HTTP Strict Transport Security）

> 伺服器告訴瀏覽器：「以後連我，一律用 HTTPS」。

**分層**：[L7 應用層](./network-layers.md)：HTTP 回應 header

## 解決什麼問題

使用者輸入 `example.com` 時，瀏覽器可能先用 HTTP 連線，再被轉到 HTTPS。第一個 HTTP 請求是明文，攻擊者可以攔下來，讓使用者一直停在 HTTP（SSL stripping 攻擊）。HSTS 讓瀏覽器根本不送出 HTTP 請求。

## 怎麼運作

伺服器在 HTTPS 回應加上：

```text
Strict-Transport-Security: max-age=31536000; includeSubDomains; preload
```

| 參數 | 意思 |
|---|---|
| `max-age` | 記住多久（秒），期間內一律用 HTTPS |
| `includeSubDomains` | 子網域也套用 |
| `preload` | 申請加入瀏覽器內建的 HSTS 清單，連**第一次**造訪都直接用 HTTPS |

- 瀏覽器記住之後，輸入 `http://` 會在**瀏覽器內部**直接改成 `https://`，不送出任何 HTTP 請求（Chrome 會顯示 307 Internal Redirect）。
- 憑證有問題時，使用者無法點「繼續前往」。
- **小心**：設了 `preload` 很難撤回，所有子網域都必須支援 HTTPS。

## 親手觀察

```bash
curl -sI https://github.com | grep -i strict-transport-security
```

Chrome 可以在 `chrome://net-internals/#hsts` 查詢某個網域的 HSTS 狀態。

## 面試常問

- HSTS 解決什麼問題？跟 301 轉址有什麼不同？
- 第一次造訪怎麼辦？（preload 清單）

## 回到流程

[第 1 站：輸入網址](../README.md#1-輸入網址)
