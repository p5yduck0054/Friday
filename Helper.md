# CEHP 考前總攻略（2025 版）

> 單一速查檔：考題方向 + 最速流程 + 每條指令附範例 + GUI 操作 + 答案欄位對照。
> 題目數值每次會換，這份練的是「看到題目 → 知道用哪條指令 → 抄哪個欄位」。
> 2025 題庫以 `CEHP_exam/CEHP2025-EXAM-Answers.pdf` 為主，另可搭配 Engage Part I–IV 練完整流程。

---

## 0. 30 秒總覽

- 2025 題庫約 **主考 21 題 + backup questions，6 小時，70% 通過**；目標不要只抓 14 題，而是穩定拿下 **15–18 題**。
- 核心：**快題先做、掃描丟背景、一次掃描多題共用、卡 5 分鐘就跳、提交前核 Format。**
- 隨身開 3–4 個終端：T1 掃描、T2 Web 快題、T3 讀題做筆記、T4 備工具。

## 0.5 2025 題型對照與作答優先序

| 題型 | 先做？ | 對應攻略章節 | 通常要抓的欄位 |
| --- | --- | --- | --- |
| 存活主機數、Nmap 服務/版本 | ✅ 高 | 3.1、3.3 | `Status: Up`、`VERSION`、IP |
| DC 列舉 | ✅ 高 | 3.2 | `Product_Version`、`DNS_Computer_Name` |
| Web 偵察（Server/ETag/CMS/NS） | ✅ 高 | 3.10、3.17 | header、WhatWeb 結果 |
| 雜湊 / CRC / base64 | ✅ 高 | 3.12、3.8 | hash、CRC32 |
| 流量分析（DDoS/MQTT/ARP） | ✅ 高 | 3.9 | endpoints、MQTT topic |
| 弱密碼 + 取檔 | 中 | 3.4 | hydra 密碼、檔案內容 |
| SQL Injection | 中 | 3.11、4.1、4.2 | DB table 欄位 |
| 提權 | 中 | 3.5 | flag 內容 |
| ADB / Android | 中 | 3.6、4.8 | 檔案內容、CRC、國碼、keycode |
| VeraCrypt / 密碼破解 | 中 | 3.13、4.5 | 解密後檔案內容 |
| 弱點掃描 | 中 | 3.15、3.16、4.4 | QoD、CVE、弱點名稱 |
| 無線 | 中 | 3.14 | Wi-Fi 密碼或長度 |
| Web RCE / 較難 exploit | 後 | 3.11、4.1 | flag |

**建議順序：**

1. 開場先掃描、先做上表「✅ 高」的快題。
2. 再處理 hydra、SQLi、ADB、VeraCrypt 等標準 SOP 題。
3. 難題一律設 15–20 分鐘時間盒，卡住先跳。

---

## 1. 開場 10 分鐘（照做）

**先認網段，不要用背的。** 2025 題庫常見網段有 `10.10.55.0/24`、`192.168.44.0/24`、`172.20.0.0/24`，Engage 則多為 `192.168.10.0/24`、`172.30.10.0/24`。每次以 `ip a`、`ip route` 和題目文字為準。

```shell
# 1) 確認自己與網段
ip a
ip route

# 2) 一鍵掃描丟背景，進度寫到 log（網段換成題目給的）
bash fast_scan.sh 10.10.55.0/24 ./scan_out > scan_out.log 2>&1 &

# 若沒有 fast_scan.sh，直接跑常見埠掃描
sudo nmap -sS -sV --open -T4 --min-rate 2000 --max-retries 2 \
  -p 21,22,23,25,53,80,88,139,389,443,445,464,636,1433,3306,3389,5555,6703,9871,3268,3269 \
  10.10.55.0/24 -oA scan_out/services > scan_out.log 2>&1 &

# 3) 趁掃描先做不用等掃描的 Web 快題
for u in www.cehorg.com cinema.cehorg.com movies.cehorg.com \
         training.cehorg.com cybersec.cehorg.com www.certifiedhacker.com; do
  (curl -sI "http://$u" > "/tmp/$u.headers"; whatweb "http://$u" > "/tmp/$u.whatweb") &
done
wait
cat /tmp/*.headers /tmp/*.whatweb
```

**掃描跑完了沒？** 用另一個終端追 log：

```shell
tail -f scan_out.log
```

看到 `[*] 完成。結果在：./scan_out` 就是掃完了，按 `Ctrl+C` 退出 `tail`。

---

## 2. 只掃題庫會考的埠（一次掃完，多題共用）

```shell
COMMON_PORTS="21,22,23,25,53,80,88,139,389,443,445,464,636,1433,3306,3389,5555,6703,9871,3268,3269"

sudo nmap -sS -sV --open -T4 --min-rate 2000 --max-retries 2 --host-timeout 4m \
  -p "$COMMON_PORTS" 10.10.55.0/24 -oA scan_out/services
```

| 埠 | 對應題型 |
| --- | --- |
| 21 | FTP 弱密碼取檔 |
| 22 | SSH 登入 / 提權 |
| 23 | Telnet 遠端登入 |
| 25 / 465 / 587 | SMTP、Mercury |
| 53 | DNS / DC |
| 80 / 443 | WAMP、Web 偵察、SQLi、DVWA |
| 88 / 389 / 464 / 636 / 3268 / 3269 | Domain Controller |
| 139 / 445 | SMB 弱密碼 |
| 1433（TCP）/ 1434（UDP） | MSSQL |
| 3306 | MySQL |
| 3389 | RDP |
| 5555 | Android ADB |
| 6703 / 9871 | Theef RAT |

更快的主機發現替代（視環境可用）：

```shell
sudo arp-scan --local
sudo netdiscover -r 10.10.55.0/24
```

RAT 題需要不常見埠時，才對少數主機跑全埠：

```shell
sudo masscan -p1-65535 10.10.55.0/24 --rate=5000
```

---

## 3. 分題型速查（每條都附範例）

### 3.1 存活機器數（可能排除 gateway）

```shell
sudo nmap -sn -T4 --min-rate 3000 --max-retries 1 192.168.10.0/24 --exclude 192.168.10.1 -oG - \
  | awk '/Status: Up/{c++} END{print c}'
# 答案例：5
```

### 3.2 Domain Controller：IP / 版本 / FQDN / NetBIOS / DNS Tree

```shell
# 用 DC 專屬埠定位
sudo nmap -p 53,88,389,445,464,636,3268,3269 --open 192.168.0.0/24
# → DC IP 例：192.168.0.222

# Product Version：主要看 rdp-ntlm-info 的 Product_Version 欄（可用 smb-os-discovery 輔助）
sudo nmap -Pn -p 3389 --script rdp-ntlm-info 192.168.0.222
sudo nmap -Pn -p 445 --script smb-os-discovery 192.168.0.222
# → 例：10.0.20348（Windows Server 2022 build）

# FQDN / NetBIOS / DNS Tree Name（同上兩個 script）
```

**答案欄位對照：**

| 題目要的 | 看哪個欄位 | 範例 |
| --- | --- | --- |
| Product Version | `Product_Version` | `10.0.20348` |
| FQDN | `DNS_Computer_Name`（或 `DNS_Domain_Name`） | `AdminTeam.ECCCEH.com` |
| NetBIOS_Domain_Name | `NetBIOS_Domain_Name` | `SKILL.CEH`（示範值） |
| DNS_Tree_Name | `DNS_Tree_Name` | `SKILL.CEH.com`（示範值） |

> 註：`SKILL.CEH` 系列只是欄位示範，CEHP_exam 兩份題庫沒有給 NetBIOS / DNS Tree 的實際值，作答以當場掃描結果為準，別死記。

### 3.3 找某服務主機 IP / 版本

```shell
sudo nmap -p 80 --open -sV 10.10.55.0/24     # WAMP → 例：172.20.0.16
sudo nmap -p 22 --open -sV 10.10.55.0/24     # OpenSSH → 例：8.9p1
sudo nmap -p 3306 --open -sV 172.30.10.0/24  # MySQL
sudo nmap -p 1433 --open -sV 192.168.10.0/24 # MSSQL
sudo nmap -sU -p 1434 --script ms-sql-info 192.168.10.0/24  # MSSQL 動態埠
sudo nmap -p 25,465,587 --open -sV 172.30.10.0/24 # SMTP
```

### 3.4 弱密碼 + 取檔

```shell
# SSH / FTP / SMB / RDP / Telnet 共用 Hydra
hydra -L /root/Desktop/user.txt -P /root/Desktop/pass.txt 192.168.0.1 ssh
hydra -L user.txt -P pass.txt ftp://192.168.0.1
hydra -L user.txt -P pass.txt 192.168.0.1 smb
hydra -L user.txt -P pass.txt 192.168.0.1 rdp
hydra -L user.txt -P pass.txt 192.168.0.1 telnet
```

```shell
# SMB 取檔
smbclient -L //192.168.0.1
smbclient //192.168.0.1/share
get Sniffer.txt

# FTP 取檔
ftp 192.168.0.1
get Credential.txt

# SSH/Telnet 登入後找檔
find / -name "NetworkPass.txt" 2>/dev/null
cat /path/NetworkPass.txt
```

### 3.5 垂直提權到 root

```shell
ssh marcus@192.168.0.1        # 密碼例：M3rcy@123
sudo -i
find / -name imroot.txt 2>/dev/null
cat /path/imroot.txt
# 答案例：JH8754@#!
```

### 3.6 Android 行動裝置（ADB）

```shell
sudo nmap -p 5555 --open 10.10.55.0/24
adb connect 192.168.0.14:5555
adb devices
adb shell
adb pull /sdcard/scan/ /root/
```

### 3.7 RAT（Theef）

```shell
sudo nmap -p 9871,6703 --open 10.10.55.0/24
# Theef Client.exe → 輸入目標 IP → Connect → File Explorer 找 sa_code.txt / Scan 資料夾
```

- 舊題：取 `sa_code.txt` 內容（例：`CA#89bDc`）。
- 2025 題：算 `Scan` 資料夾內被偷的檔案數，例：`5`。

### 3.8 惡意程式分析（離線秒答）

```shell
file Strange_File-1
readelf -h Strange_File-1     # entry point 位址
readelf -l Strange_File-1     # PT_LOAD(0) 大小
sha224sum Strange_File-1
ent evil.elf                  # entropy
sha384sum evil.elf            # 取最後 4 字元
```

PE 檔用 DIE / PEview（見 4.3）。

### 3.9 流量分析（用 tshark，別開 GUI）

```shell
capinfos Evil-traffic.pcapng
tshark -r Evil-traffic.pcapng -z endpoints,ipv4

# DDoS：找發最多封包的來源 IP
tshark -r Evil-traffic.pcapng -Y "tcp.flags.syn==1 && tcp.flags.ack==0" \
  -T fields -e ip.src | sort | uniq -c | sort -nr | head
# → 例：172.20.0.21

# DDoS 另一問：least IPv4 packet count（例：19554）
tshark -r Evil-traffic.pcapng -z endpoints,ipv4
# 看各 IP 的 Packets 欄；題目問 least 就取最小、問 most 就取最大

# IoT MQTT
tshark -r iot.pcap -Y "mqtt" -V | less

# Session hijacking 協定
tshark -r sniffsession.pcap -T fields -e _ws.col.Protocol | sort | uniq -c | sort -nr | head
# → 例：ARP
```

### 3.10 Web 偵察（送分快題）

```shell
curl -sI http://movies.cehorg.com            # Server / ETag
whatweb http://www.cehorg.com                 # CMS 例：WordPress
dig NS certifiedhacker.com +short             # Name servers
dig NS eccouncil.org +short | grep -i cloudflare   # 負載平衡例：cloudflare
```

### 3.11 Web 攻擊

```shell
# SQLi：先探 DB，不要一次 dump 全部
sqlmap -u "http://cinema.cehorg.com/viewprofile.aspx?id=1" \
  --cookie="mscope=1jwuydl=;" --batch --dbs --threads 8 --timeout 10

sqlmap -u "http://cinema.cehorg.com/viewprofile.aspx?id=1" \
  --cookie="mscope=1jwuydl=;" --batch -D moviescope -T user-Login --dump

# 暴力破解登入
hydra -l adam -P /root/Desktop/pass.txt www.cehorg.com http-post-form \
  "/login.php:user=^USER^&pass=^PASS^:F=incorrect" -t 10

# XSS 測試：表單塞
<script>alert(1)</script>
<img src=x onerror=alert(1)>

# Command injection 算使用者數
; cat /etc/passwd | wc -l
| whoami
&& net user

# 參數篡改：直接改 URL
http://movies.cehorg.com/user?id=1003
```

### 3.12 隱寫 / 加密 / 雜湊

```shell
file MyTrip.jpg; strings MyTrip.jpg; binwalk MyTrip.jpg
steghide extract -sf MyTrip.jpg
crc32 hide.png
echo "SGVsbG8=" | base64 -d

# MD5 破解：先貼 hashes.com，不行再 local
hash-identifier Hash.txt
hashcat -m 0 Hash.txt /usr/share/wordlists/rockyou.txt --force --show
john --format=Raw-MD5 --wordlist=/usr/share/wordlists/rockyou.txt Hash.txt
```

### 3.13 VeraCrypt + 雜湊破解

```shell
# 1) 先解出密碼（優先貼 hashes.com，不行再 local）
hash-identifier Hash2crack.txt
hashcat -m 0 Hash2crack.txt /usr/share/wordlists/rockyou.txt --force --show

# 2) VeraCrypt GUI → Select File → Mount → 輸入密碼
# 3) 開啟 EC_data.txt / Confidential.txt 取 flag
```

### 3.14 無線 / IoT

```shell
aircrack-ng WirelessCapture.cap
aircrack-ng -b 6C:24:A6:3E:01:59 -w /root/Desktop/wifipass.txt WirelessCapture.cap
# → KEY FOUND! [ password1 ]
```

- 舊題：直接填 Wi-Fi 密碼，例 `password1`（9 字元）。
- 2025 題：問「密碼共幾個字元」，例 `9`；capture 名可能為 `W!F!_Pcap.cap`。

### 3.15 弱點掃描

```shell
sudo nmap -Pn --script vuln 192.168.44.32
# OpenVAS：https://127.0.0.1:9392 → Target → Task(Full and fast) → Results
```

### 3.16 弱點掃描補充：QoD / CWE / SMB signing / FTP

```shell
# OpenVAS：Target → Task（Full and fast）→ Results
# QoD 只填數字，例：70（不帶 %）
# FTP 弱點：Results 過濾 ftp → FTP Unencrypted Cleartext Login

# SMB Message Signing 是否 required
sudo nmap -Pn -p 445 --script smb2-security-mode,smb-security-mode 172.30.10.200
# 顯示 enabled but not required → 題目問 required 填 No

# CWE-276 名稱：Incorrect Default Permissions
```

### 3.17 Web 補充：爬蟲、clickjacking、DVWA、MSSQL UDP

```shell
# images 資料夾 live png 檔數
dirb http://movies.cehorg.com/images/ -X .png
# 或
ffuf -u http://movies.cehorg.com/images/FUZZ \
  -w /usr/share/wordlists/dirb/common.txt -e .png -mc 200

# Clickjacking：看回應 header 有無防護
curl -sI http://www.goodshopping.com | grep -i 'x-frame-options\|content-security-policy'
# 沒有 X-Frame-Options / frame-ancestors → 有漏洞填 Yes

# DVWA 上傳檔案解 base64
# 登入 admin/password → 開 /hackable/uploads/ → 複製 base64
echo "SGVsbG8=" | base64 -d

# MSSQL 動態埠
sudo nmap -sU -p 1434 --script ms-sql-info 192.168.10.0/24
```

---

## 4. GUI 工具逐步操作

### 4.1 Burp Suite → 存 request → sqlmap

1. 瀏覽器 proxy 設 `127.0.0.1:8080`。
2. Burp 開 Intercept，送出帶參數的 request（例：`id=1`）。
3. 在 request 上右鍵 → `Save item` 存成 `req.txt`。
4. 跑 sqlmap：

```shell
sqlmap -r req.txt --batch --dbs
sqlmap -r req.txt --batch -D <db> --tables
sqlmap -r req.txt --batch -D <db> -T <table> --dump
```

### 4.2 JSQL Injection（不熟 sqlmap 時）

1. 開啟 Parrot 的 JSQL Injection。
2. 貼上帶參數 URL，例：`http://cybersec.cehorg.com/blog?id=1`。
3. 點 Attack / Check injection。
4. 左邊展開 Databases → Tables → 找 Flag 欄位。

### 4.3 DIE / PEview（惡意程式 entry point）

1. 開啟 `die.exe` → 上傳目標檔 → `File Info` 看 entry point address。
2. PEview：開啟 PE 檔 → `IMAGE_OPTIONAL_HEADER` → `AddressOfEntryPoint`。

### 4.4 OpenVAS（弱點掃描）

1. 登入 `https://127.0.0.1:9392`（帳密看題目，常 admin/password）。
2. `Configuration → Targets → New Target`：填目標 IP。
3. `Scans → Tasks → New Task`：Scan Config 選 `Full and fast`。
4. 執行，完成後開 `Reports / Results`。
5. 用 Severity / 關鍵字過濾，讀 QoD、CVE、弱點名稱。

### 4.5 VeraCrypt（掛載加密 volume）

1. 先用 hashes.com 解出 hash 密碼。
2. 開啟 VeraCrypt → `Select File` 選 volume 檔 → `Mount`。
3. 輸入密碼 → 選磁碟代號 → 開啟檔案（`EC_data.txt` / `Confidential.txt`）。

### 4.6 Wireshark（GUI 備用）

1. 開 pcap。
2. DDoS：`Statistics → IPv4 Statistics → Source and Destination Addresses`。
3. 過濾：`tcp.flags.syn == 1 && tcp.flags.ack == 0`。
4. IoT：filter 輸入 `mqtt`。
5. ARP：filter 輸入 `arp`。

### 4.7 Theef RAT（GUI）

1. 開啟 Theef Client。
2. 輸入目標 IP，點 Connect。
3. File Explorer 找 `sa_code.txt` / `Scan` 資料夾。

### 4.8 PhoneSploit（Android）

1. `cd PhoneSploit && python3 phonesploit.py`。
2. 主選單輸入 `1`，輸入 ADB IP（例：`192.168.10.121`）連線。
3. 依提示輸入 `N` 翻頁，找到並輸入選項編號。
4. 常用選項：`34` Contacts dump、`36` Pull APK、`39` Keycode。
5. 依提示指定本機輸出位置，再開啟匯出檔找答案。

### 4.9 BCtext Encoder（解密）

1. 取得密碼檔（如 `pawned.txt`）。
2. 開啟 BCtext Encoder → `Open` 選加密檔。
3. 貼入密碼 → `Decrypt` → 讀取明文。

### 4.10 CrypTool（對稱式解密）

1. 用檔名判斷 key length 與 hex key，例如 `cryt-128-06encr.hex` 表示 128-bit、key `06`。
2. 開啟 CrypTool，`Encrypt/Decrypt → Symmetric (Modern) → Further Algorithms → Twofish`。
3. 選 128-bit，key 填入 16 個 `06`。
4. 解密後讀出 hidden text。

### 4.11 MD5 Calculator（檔案完整性）

1. 開啟 MD5 Calculator，把檔案或整個資料夾加入。
2. 計算 MD5，與 `FileHashes.txt` 比對。
3. 找出雜湊不同者，答案只填檔名、不含副檔名、保留大小寫。

### 4.12 Process Monitor（Procmon）

1. `File → Open` 開啟 `.PML`。
2. `Edit → Find` 搜尋惡意程序名稱，例如 `H3ll0.exe`。
3. 雙擊事件，`Event Properties → Process` 讀 `Parent PID`。

---

## 5. 答案欄位總對照表

| 題型 | 工具 | 抓哪個欄位 / 位置 | 答案型態 |
| --- | --- | --- | --- |
| DC 版本 | `rdp-ntlm-info` / `smb-os-discovery` | `Product_Version` | `NN.N.NNNNN` |
| DC FQDN | 同上 | `DNS_Computer_Name` | `AaaaaAaaa.AAAAAA.aaa` |
| NetBIOS Domain | 同上 | `NetBIOS_Domain_Name` | `AAAAA.AAA` |
| DNS Tree | 同上 | `DNS_Tree_Name` | `AAAAA.AAA.aaa` |
| 服務 IP | `nmap --open -sV` | `Nmap scan report for` 的 IP | `NNN.NN.N.NN` |
| 版本 | `nmap -sV` | `VERSION` 欄 | `N.NN.N` |
| 存活數 | `nmap -sn` | `Status: Up` 數量 | `N` |
| 弱密碼 | hydra | `[22][ssh] host ... login ... password ...` | 密碼 |
| SQLi | sqlmap / JSQL | table 內欄位 | 依 Format |
| 流量 | tshark / Wireshark | endpoints 統計 | IP / 數字 |
| 無線 | aircrack-ng | `KEY FOUND! [...]` | 密碼 |
| 雜湊 | hashes.com / hashcat | 明碼 | 混合字元 |
| QoD | OpenVAS Results | `QoD` 欄 | `NN` |
| CRC32 | `crc32` / MD5 Calculator | hash 欄位 | `NNaaNNNa` 等 |
| MD5 / SHA 檔案完整性 | `md5sum` / `sha*sum` / MD5 Calculator | hash 末段或差異檔名 | 依 Format |
| ADB / PhoneSploit | `adb pull` / PhoneSploit | 檔案內容、國碼、keycode | 依 Format |

---

## 6. 答案格式速查

| Format | 意思 | 範例 |
| --- | --- | --- |
| `N` | 數字 | `5` |
| `NN` | 二位數字 | `70` |
| `NNN.NN.N.NN` | IP | `172.20.0.21` |
| `N.NN.N` | 版本 | `1.21.6` |
| `AAA-NNNN-NNNN` | CVE | `CVE-2020-7068` |
| `AaaaaAaaa.AAAAAA.aaa` | FQDN | `AdminTeam.ECCCEH.com` |
| `NaaNNNaa` | 8 位 hex | `2bb407ea` |
| `Aa*aaNa` | 混合字元 | `Cr@ck3d` |
| `"..."` | 含引號 | `"8d13646dbb9bd61:0"` |
| `NNaaNNNa` | 8 位 CRC32 | `53ac614c` |
| `NaaNNNaa` | 8 位 CRC32/hex | `2bb407ea` |
| `+N (NNN) NNN-NNNN` | 含國碼的電話 | `+1 (555) 678-9012` |
| `Aaaaa*Aaaaaa` | 兩個大寫開頭單字，`*` 為空格/符號 | `Power Button` |
| `Aaaaaaa/**aa**aA*a` | 演算法 + 特殊符號 + 明文 | `Twofish/@!ph@|tE*t` |

---

## 7. 6 小時時間表

| 時間 | 動作 | 目標 |
| --- | --- | --- |
| 0:00–0:10 | 確認網段、丟背景掃描 | 建立地圖 |
| 0:10–1:00 | Web 偵察、參數篡改、XSS | 拿 6–8 分 |
| 1:00–2:00 | 主機發現、DC、服務列舉 | 拿 4–6 分 |
| 2:00–3:30 | 弱密碼、提權、RAT、惡意程式、流量 | 拿 4–6 分 |
| 3:30–5:00 | SQLi、隱寫、VeraCrypt、無線、IoT | 衝高分 |
| 5:00–5:50 | 重跑卡關題、逐題核 Format | 止血 |
| 5:50–6:00 | 最後檢查 | 不犯低級錯 |

---

## 8. 常見陷阱與自救

**陷阱：**

1. 沒看 Format，位數、大小寫、符號錯。
2. least / most 看反。
3. 排除 gateway 沒做，存活數多算。
4. 掃錯網段。
5. 沒加 `--open`，輸出太亂看錯。
6. sqlmap 直接 dump 全庫，等到超時。
7. 難題卡住不跳。

**卡關自救：**

```shell
ip a                          # 確認自己網段
sudo nmap -sV -p <port> --open <網段>/24
sudo nmap -p- -T4 <ip>        # 單台全埠，找不常見埠
find / -name "*關鍵字*" 2>/dev/null
file <file>; strings <file>; binwalk <file>
```

---

## 9. 考前最後確認

- [ ] 掃描先丟背景，不等。
- [ ] Web 快題先拿分。
- [ ] 埠只掃題庫常用 21 個。
- [ ] 流量用 `tshark`，無線用 `aircrack-ng`。
- [ ] SQLi 先 `--dbs` 再縮小範圍。
- [ ] 提交前逐題核 Format。
- [ ] 卡 5 分鐘就跳，最後再回頭。
- [ ] 所有操作只在授權 Lab 內執行。

## 10. 提交前 Format 檢查 SOP

每一題送出前，先問自己 4 個問題：

1. 題目要的是 IP、數字、版本、檔名、hash、密碼，還是 flag 內容？
2. 大小寫是否完全一致？（例：`EC-Council`、`Quotes`、`Power Button`）
3. 符號是否正確？（例：`&`、`@`、`^`、`*`、`/`、引號）
4. 位數是否正確？（例：CVE 是 `CVE-2020-7068`，不是只有數字）

**快速檢查表：**

| 答案類型 | 常見錯法 | 正確做法 |
| --- | --- | --- |
| IP | 少一位、多一位、掃錯網段 | 複製 nmap 輸出 |
| FQDN / hostname | 大小寫、漏 `.com` | 複製 script 欄位 |
| Hash / CRC | 取錯末段、漏字元 | `crc32` / `sha*sum` 直接複製末段 |
| 密碼 / flag | 符號、大小寫 | 貼原始結果，不手動重打 |
| QoD | 多打 `%` | 只填數字 |
| 檔名 | 多打副檔名 | 題目說 exclude extension 就去掉 |

## 11. 參考題庫與筆記

- `CEHP_Practice/01_CEH Engage Part I.md`：Module 1–5
- `CEHP_Practice/02_CEH Engage Part II.md`：Module 6–10
- `CEHP_Practice/03_CEH Engage - Part III.md`：Module 11–15
- `CEHP_Practice/04_CEH Engage - Part IV.md`：Module 16–20
- `CEHP_exam/CEHP2025-EXAM-Answers.pdf`：2025 Practical 答案卷
- `CEHP_exam/CEHP-revised.pdf`：另一版實作題答案卷

for img in $(docker images --format '{{.Repository}}:{{.Tag}}' | grep -v '<none>'); do
  if docker run --rm \
       -v /var/run/docker.sock:/var/run/docker.sock \
       aquasec/trivy:latest image "$img" \
       --format json --ignore-unfixed 2>/dev/null \
     | grep -q 'CVE-2019-13012'; then
    echo "命中 CVE-2019-13012：$img"
  fi
done
