#!/usr/bin/env bash
# fw-audit.sh - quick iptables/ip6tables rule audit (run as root)
# Usage: sudo ./fw-audit.sh
[ "$EUID" -eq 0 ] || { echo "Run as root: sudo $0"; exit 1; }

PUBLIC_OK="80 443"          # ports that are meant to be public
PASS=0; FAIL=0; WARN=0
ok()   { echo "[PASS] $1"; PASS=$((PASS+1)); }
bad()  { echo "[FAIL] $1"; FAIL=$((FAIL+1)); }
warn() { echo "[WARN] $1"; WARN=$((WARN+1)); }

echo "=== Firewall Rules Audit: $(hostname) ==="

# 1. Default policies (IPv4 + IPv6)
for tool in iptables ip6tables; do
  for chain in INPUT FORWARD; do
    pol=$($tool -S "$chain" | awk -v c="$chain" '$1=="-P" && $2==c {print $3}')
    if [ "$pol" = "DROP" ]; then ok "$tool $chain policy is DROP"
    else bad "$tool $chain policy is ${pol:-unknown} (expected DROP)"; fi
  done
done

# 2. Over-permissive ACCEPT rules
if iptables -S INPUT | grep -qE '^-A INPUT -j ACCEPT$'; then
  bad "Unconditional ACCEPT rule found in INPUT"
else ok "No unconditional ACCEPT rule in INPUT"; fi
wide=$(iptables -S INPUT | grep -E -- '-s [0-9.]+/([0-9]|1[0-6]) .*-j ACCEPT')
if [ -n "$wide" ]; then bad "ACCEPT rule with source network wider than /16: $wide"
else ok "No ACCEPT rule with a source network wider than /16"; fi

# 3. Listening TCP ports vs. what the firewall allows
inpol=$(iptables -S INPUT | awk '$1=="-P" && $2=="INPUT" {print $3}')
allowed=$(iptables -S INPUT | grep -- '-j ACCEPT' | grep -oE -- '--dports? [0-9,]+' \
          | awk '{print $2}' | tr ',' '\n' | sort -u)
for p in $(ss -tlnH | awk '$4 !~ /^127\./ && $4 !~ /^\[::1\]/ {print $4}' | sed 's/.*://' | sort -un); do
  is_public=0; echo " $PUBLIC_OK " | grep -q " $p " && is_public=1
  if [ "$inpol" != "DROP" ]; then
    if [ $is_public -eq 1 ]; then ok "Port $p is intentionally public"
    else bad "Port $p is reachable (INPUT policy is ${inpol:-unknown})"; fi
  elif ! echo "$allowed" | grep -qx "$p"; then
    if [ $is_public -eq 1 ]; then warn "Port $p is meant to be public but is blocked"
    else ok "Port $p is listening but blocked by the firewall"; fi
  elif [ $is_public -eq 1 ]; then
    ok "Port $p is intentionally public"
  elif iptables -S INPUT | grep -- "--dport $p " | grep -q -- ' -s '; then
    ok "Port $p is allowed only from a restricted source"
  else
    bad "Port $p is exposed to ANY source"
  fi
done

# 4. Duplicate rules
dups=$(iptables -S INPUT | grep '^-A' | sort | uniq -d)
if [ -z "$dups" ]; then ok "No duplicate rules"; else bad "Duplicate rules: $dups"; fi

# 5. Rules that never matched (candidates for removal)
unused=$(iptables -nvxL INPUT --line-numbers | awk 'NR>2 && $2==0 {printf "%s ", $1}')
if [ -z "$unused" ]; then ok "Every rule has matched traffic"
else warn "Rules with zero hits (review): ${unused% }"; fi

# 6. Stateful and logging rules
iptables -S INPUT | grep -q 'RELATED,ESTABLISHED' \
  && ok "Stateful rule (RELATED,ESTABLISHED) present" || bad "No stateful rule"
iptables -S INPUT | grep -q -- '-j LOG' \
  && ok "Logging rule present" || warn "No LOG rule - dropped traffic is invisible"

# 7. Persistence
[ -s /etc/iptables/rules.v4 ] \
  && ok "Rules persisted in /etc/iptables/rules.v4" \
  || warn "Rules not saved - they will be lost at reboot"

echo "Summary: $PASS passed, $WARN warnings, $FAIL failed"
[ "$FAIL" -eq 0 ]
