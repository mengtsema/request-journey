# UDP（User Datagram Protocol）

> 不建立連線、不保證送達的傳輸協定，換來的是簡單和低延遲。

**分層**：[L4 傳輸層](./network-layers.md)

## 解決什麼問題

有些應用寧可快，也不要等重傳：DNS 一問一答、即時語音視訊、線上遊戲。晚到的資料已經沒用，TCP 的重傳和順序保證反而拖慢速度。

## 跟 TCP 比較

| 項目 | TCP | UDP |
|---|---|---|
| 連線 | 要先三次握手 | 不用，直接送 |
| 可靠性 | 保證送達、有順序 | 不保證，可能遺失、亂序 |
| 流量與壅塞控制 | 有 | 沒有 |
| header | 至少 20 bytes | 8 bytes |
| 傳輸單位 | 位元組串流 | 一個一個獨立的資料包 |
| 常見用途 | HTTP/1.1、HTTP/2、SSH、資料庫 | DNS、DHCP、語音視訊、遊戲、[QUIC](./quic.md) |

- 需要可靠性的話，由應用層自己處理。QUIC 就是在 UDP 上自己實作可靠傳輸。

## 親手觀察

```bash
ss -uan                              # UDP socket
sudo tcpdump -i any -nn udp port 53  # 同時在另一個視窗執行 dig example.com
```

## 面試常問

- TCP 和 UDP 的差別？各自適合什麼場景？
- DNS 為什麼用 UDP？
- 用 UDP 怎麼做到可靠傳輸？（應用層自己加序號、ACK、重傳，例如 QUIC）

## 回到流程

[第 2 站：查詢 DNS](../README.md#2-查詢-dns)、[第 4 站：建立連線](../README.md#4-建立連線)
