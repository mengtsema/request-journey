# DHCP（Dynamic Host Configuration Protocol）

> 讓剛接上網路的裝置自動拿到 IP、子網路遮罩、預設閘道和 DNS 伺服器位址。

**分層**：[L7 應用層](./network-layers.md)。⚠️ 功能是設定 L3 的 IP 位址，但協定本身是跑在 UDP 67／68 上的應用層協定

## 解決什麼問題

每台裝置都要有 IP 才能上網。手動設定容易打錯、IP 重複，裝置一多根本管不動。DHCP 讓路由器或 DHCP 伺服器統一發放，用完收回。

## 怎麼運作：DORA 四步

| 步驟 | 方向 | 說明 |
|---|---|---|
| **D**iscover | 用戶端 → 廣播 | 「有沒有 DHCP 伺服器？」此時還沒有 IP，用 `0.0.0.0` 廣播到 `255.255.255.255` |
| **O**ffer | 伺服器 → 用戶端 | 「這個 IP 給你用，租期 X 小時」 |
| **R**equest | 用戶端 → 廣播 | 「我要這個 IP」。廣播是為了讓其他伺服器知道沒選它們 |
| **A**ck | 伺服器 → 用戶端 | 「確認，開始用吧」 |

- 走 UDP：伺服器用 port 67，用戶端用 port 68。
- **租期（lease）**：IP 是借的，過一半時間會主動續約。
- **DHCP relay**：DHCP 伺服器在別的網段時，由路由器轉送廣播。

## 親手觀察

```bash
ip addr                         # 看拿到的 IP
cat /var/lib/dhcp/dhclient.leases   # Linux 的租約紀錄（路徑依發行版而異）
ipconfig getpacket en0          # macOS 看 DHCP 回應內容
sudo tcpdump -i any port 67 or port 68   # 重新連網時抓 DORA 封包
```

## 面試常問

- DORA 四步是什麼？為什麼 Request 也要廣播？
- 拿不到 IP 時會怎樣？（Windows、macOS 會給自己一個 `169.254.x.x` 的鏈路本地位址）
- DHCP 伺服器在別的網段怎麼辦？（DHCP relay）

## 回到流程

[第 0 站：連上網路](../README.md#0-連上網路)
