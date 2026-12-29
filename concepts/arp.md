# ARP（Address Resolution Protocol）

> 在同一個區域網路裡，把 IP 位址查成 MAC 位址。

**分層**：[L2 資料鏈結層](./network-layers.md)。⚠️ 有爭議：用 L3 的 IP 查 L2 的 MAC，封包直接裝在乙太網路框架裡、不經過 IP，常被稱為「L2.5」

## 解決什麼問題

IP 決定封包「最後要去哪」，但在區域網路裡實際傳送靠的是網卡的 MAC 位址。電腦知道預設閘道的 IP，卻不知道它的 MAC，就需要 ARP 來問。

## 怎麼運作

1. 先查自己的 ARP 快取，有就直接用。
2. 沒有就**廣播** ARP Request：「誰是 192.168.1.1？請告訴 192.168.1.10」。
3. 擁有這個 IP 的裝置**單播**回覆 ARP Reply：「我是，MAC 是 aa:bb:cc:dd:ee:ff」。
4. 記進快取，過一段時間後失效。

- **只在同一個網段有效**：要送到外網，問的是**預設閘道**的 MAC，不是目標伺服器的。
- **Gratuitous ARP**：主動宣告「這個 IP 是我的」，用在 IP 切換、偵測 IP 衝突。
- **IPv6 沒有 ARP**，改用 NDP（Neighbor Discovery Protocol）。

## 親手觀察

```bash
ip neigh            # Linux 的 ARP 快取（舊指令：arp -n）
arp -a              # macOS、Windows
sudo tcpdump -i any arp
```

## 面試常問

- 為什麼有了 IP 還需要 MAC？（IP 是邏輯位址、跨網路用；MAC 是實體位址、同一段網路傳送用）
- 送封包到外網時，ARP 問的是誰的 MAC？（預設閘道）
- 什麼是 ARP spoofing？（偽造 ARP 回覆，冒充閘道竊聽流量）

## 回到流程

[第 0 站：連上網路](../README.md#0-連上網路)
