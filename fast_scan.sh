#!/usr/bin/env bash
# 快速掃描：先找存活主機，再只掃常用埠。
# 用法： bash fast_scan.sh <網段/CIDR> [輸出目錄]
set -euo pipefail

SUBNET="${1:?用法： $0 <網段/CIDR> [輸出目錄]}"
OUTDIR="${2:-./scan_out}"

# 確認執行者有 root 或免密 sudo 權限（後續會用到 sudo nmap）
if [ "$(id -u)" -ne 0 ] && ! sudo -n true 2>/dev/null; then
  echo "[!] 需要 root 或免密 sudo 權限。請改用 root 執行，或先設定 NOPASSWD。" >&2
  exit 1
fi

mkdir -p "$OUTDIR"

COMMON_PORTS="21,22,23,25,53,80,88,139,389,443,445,464,636,1433,3306,3389,5555,6703,9871,3268,3269"

echo "[*] 主機發現：$SUBNET"
sudo nmap -sn -T4 --min-rate 3000 --max-retries 1 "$SUBNET" -oG "$OUTDIR/hosts.gnmap"

mapfile -t UP < <(awk '/Status: Up/{print $2}' "$OUTDIR/hosts.gnmap")

if [ "${#UP[@]}" -eq 0 ]; then
  echo "[!] 沒找到存活主機"
  exit 0
fi

printf '[*] 存活主機 %d 台\n' "${#UP[@]}"
printf '%s\n' "${UP[@]}" | tee "$OUTDIR/up_hosts.txt"

TARGETS="$(paste -sd, - "$OUTDIR/up_hosts.txt")"

echo "[*] 對存活主機做常用埠服務掃描"
sudo nmap -sS -sV --open -T4 --min-rate 2000 --max-retries 2 --host-timeout 4m \
  -p "$COMMON_PORTS" "$TARGETS" -oA "$OUTDIR/services"

echo "[*] 完成。結果在：$OUTDIR"
echo "[*] 可先看： grep -E 'open' $OUTDIR/services.gnmap"
