# 網路分層（OSI 七層與 TCP/IP 五層）

> 把網路通訊拆成好幾層，每一層只負責一件事，並且只跟上下兩層打交道。

## 解決什麼問題

網路通訊要處理的事情太多：電訊號怎麼傳、同一段網路怎麼送、跨網路怎麼找路、資料怎麼可靠送達、應用程式怎麼溝通。分層之後，每一層可以獨立演進：Wi-Fi 換成光纖不影響 HTTP，HTTP/1.1 換成 HTTP/2 也不用改路由器。

## 兩種模型

| OSI 七層 | TCP/IP 五層（本 repo 採用） | 負責什麼 | 傳輸單位 | 位址 | 設備、例子 |
|---|---|---|---|---|---|
| L7 應用層 | **應用層** | 應用程式之間的溝通 | 訊息（message） | 網域名稱、URL | [HTTP](./http.md)、[DNS](./dns.md)、[DHCP](./dhcp.md)；L7 [負載平衡器](./load-balancer.md)、[反向代理](./reverse-proxy.md) |
| L6 表現層 | （併入應用層） | 資料格式、編碼、加密 | | | 常有人把 [TLS](./tls.md) 歸在這裡 |
| L5 會議層 | （併入應用層） | 建立、維持、結束會談 | | | |
| L4 傳輸層 | **傳輸層** | 程式對程式的傳送，可靠性與流量控制 | 區段（segment）／資料包（datagram） | port | [TCP](./tcp.md)、[UDP](./udp.md)、[QUIC](./quic.md)；L4 負載平衡器 |
| L3 網路層 | **網路層** | 跨網路找路，主機對主機 | 封包（packet） | IP 位址 | [IP](./ip.md)、[路由](./routing.md)、[NAT](./nat.md)；路由器 |
| L2 資料鏈結層 | **鏈結層** | 同一段網路內，相鄰節點之間的傳送 | 框架（frame） | MAC 位址 | 乙太網路、Wi-Fi、[ARP](./arp.md)；交換器 |
| L1 實體層 | **實體層** | 把位元變成電、光、無線訊號 | 位元 | | 網路線、光纖、無線電 |

- **OSI** 是理論上的參考模型，L5、L6 在實務上很少單獨存在。
- **TCP/IP 五層**比較貼近網際網路的實際運作，《Computer Networking: A Top-Down Approach》用的就是這個模型。
- 業界還是習慣用 OSI 的編號說話，例如「L4 負載平衡」「L7 防火牆」。

## 封裝：資料怎麼一層一層包起來

```text
應用層      [ HTTP 請求 ]
傳輸層      [ TCP header | HTTP 請求 ]                         ← 加上 port
網路層      [ IP header | TCP header | HTTP 請求 ]             ← 加上 IP
鏈結層      [ 乙太網路 header | IP | TCP | HTTP 請求 | trailer ] ← 加上 MAC
實體層      010110……
```

送出時由上往下一層層加 header（封裝），收到時由下往上一層層拆開（解封裝）。路由器只拆到 L3 看 IP 決定往哪送；交換器只看 L2 的 MAC；L7 負載平衡器要拆到 HTTP 才能依網址分流。

## 分層有爭議的概念

| 概念 | 爭議 |
|---|---|
| [ARP](./arp.md) | 用 L3 的 IP 查 L2 的 MAC，封包直接裝在乙太網路框架裡，常被稱為「L2.5」 |
| [TLS](./tls.md) | OSI 裡有人歸 L5、有人歸 L6；TCP/IP 模型通常視為應用層的一部分 |
| [QUIC](./quic.md) | 功能是傳輸層，但實作在 UDP 之上，又內建 TLS |
| [NAT](./nat.md) | 改 IP 是 L3，連 port 一起改就碰到 L4 |
| [DHCP](./dhcp.md) | 功能是設定 L3 的位址，協定本身卻是跑在 UDP 上的應用層協定 |
| [路由](./routing.md)協定 | OSPF 直接裝在 IP 封包裡、BGP 跑在 TCP 上，但服務的是 L3 的轉送 |

面試被問到這些，把「為什麼有爭議」講出來，比硬給一個答案更好。

## 親手觀察

```bash
sudo tcpdump -i any -e -nn -c 5 port 443   # -e 會印出 L2 的 MAC 位址，接著是 L3 的 IP、L4 的 port
```

用 Wireshark 抓一個 HTTPS 請求，點開任一封包，可以看到由下往上的 Ethernet → IP → TCP → TLS 一層一層。

## 面試常問

- OSI 七層是哪七層？跟 TCP/IP 模型有什麼不同？
- 路由器、交換器各在哪一層？
- L4 和 L7 負載平衡的差別？
- ARP、TLS 在哪一層？
- 什麼是封裝？

## 回到流程

[分層對照](../README.md#分層對照)
