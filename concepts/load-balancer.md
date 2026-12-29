# 負載平衡器（Load Balancer）

> 把請求分散到多台伺服器，任何一台壞掉都不影響服務。

**分層**：[L4 或 L7](./network-layers.md)，依類型而定（差別見下方）

## 解決什麼問題

一台伺服器有效能上限，壞掉就整個停擺（單點故障）。加更多台機器（水平擴充）之後，需要有人決定每個請求給誰，並且避開壞掉的那台。

## L4 和 L7

L4、L7 指的是[網路分層](./network-layers.md)的第 4 層（傳輸層）和第 7 層（應用層）。

| 類型 | 看得到什麼 | 能做什麼 | 例子 |
|---|---|---|---|
| **L4**（傳輸層） | IP、port、TCP／UDP | 依連線分配，速度快，不解析內容 | AWS NLB、LVS、HAProxy（TCP 模式） |
| **L7**（應用層） | HTTP 的路徑、header、cookie | 依網址分流（`/api` 和 `/static` 分開）、改寫 header、TLS 終止 | AWS ALB、nginx、HAProxy、Envoy |

## 分配演算法

| 演算法 | 說明 | 適合 |
|---|---|---|
| Round Robin | 輪流分 | 每台規格相同、請求差不多 |
| Weighted Round Robin | 依權重分 | 機器規格不同 |
| Least Connections | 給目前連線最少的 | 請求處理時間差很多 |
| IP Hash／一致性雜湊 | 同一個來源固定到同一台 | 需要黏著，或後端是快取 |

- **健康檢查**：定期打 `/health`，失敗就移出名單，恢復再加回來。
- **Sticky session**：同一個使用者固定到同一台。能解決 session 存在單機的問題，但擴充和故障轉移都變差，更好的做法是把 session 集中存放。
- **保留真實 IP**：經過 L7 負載平衡器後，後端看到的來源是負載平衡器，要看 `X-Forwarded-For` header；L4 可以用 Proxy Protocol。
- **負載平衡器本身也要備援**：主備切換或用雲端託管服務。
- **DNS 層的負載平衡**（GSLB）：在多個資料中心之間分流。

## 親手觀察

```bash
for i in $(seq 5); do curl -s https://example.com -o /dev/null -w '%{remote_ip}\n'; done
# 多次查詢，看是否連到不同 IP（DNS 輪詢）
```

## 面試常問

- L4 和 L7 負載平衡的差別？
- 常見的分配演算法？什麼時候用哪個？
- 後端怎麼拿到使用者的真實 IP？
- 負載平衡器自己掛了怎麼辦？

## 回到流程

[第 7 站：進入伺服器](../README.md#7-進入伺服器)
