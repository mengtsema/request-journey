# CDN（Content Delivery Network）

> 把內容複製到全世界很多個節點，讓使用者從最近的節點拿資料。

**分層**：主要在 [L7 應用層](./network-layers.md)（快取 HTTP 內容）；把使用者導到最近的節點，靠 L3 的 anycast 或 L7 的 DNS

## 解決什麼問題

伺服器在美國，台灣的使用者每次請求都要跨太平洋，一個來回就要上百毫秒；流量一大，來源伺服器也撐不住。CDN 在各地放節點（PoP），把內容放到離使用者最近的地方。

## 怎麼運作

1. **導到最近的節點**：用 DNS 依使用者位置回傳不同 IP，或用 **anycast**：全世界的節點宣告同一個 IP，由路由自然導到最近的那個。
2. **快取命中（hit）**：節點有這份內容而且沒過期，直接回應。
3. **快取未命中（miss）**：節點向**來源站**（origin）拿，回應使用者並存起來。
4. 快取多久，依來源站的 [HTTP 快取](./http-cache.md) header（`Cache-Control`、`s-maxage`）決定。

- **快取鍵（cache key）**：預設是網址；query string、header 是否納入要小心設定，否則命中率會很低。
- **清除快取（purge）**：內容更新時主動清掉，或用檔名加版本號避開。
- **附加功能**：在邊緣終止 TLS、擋 DDoS、WAF、壓縮圖片、在邊緣執行程式。
- **動態內容**也能受益：節點和來源站之間維持長連線、走較好的路線。

## 親手觀察

```bash
dig www.cloudflare.com              # 看到的是 CDN 的 IP
curl -sI https://www.cloudflare.com | grep -iE 'cf-cache-status|age|server|x-cache'
# cf-cache-status: HIT／MISS、Age（在快取裡放了幾秒）
```

## 面試常問

- CDN 怎麼把使用者導到最近的節點？（GeoDNS、anycast）
- 內容更新了，使用者還拿到舊的怎麼辦？
- 哪些內容適合放 CDN？（靜態資源最適合；個人化內容要設 `private` 或不快取）

## 回到流程

[第 6 站：經過 CDN](../README.md#6-經過-cdn)
