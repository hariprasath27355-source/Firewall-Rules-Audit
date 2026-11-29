# Firewall-Rules-Audit
Firewall Rules Audit (Linux iptables)

Configure a Linux firewall from scratch with iptables, audit a weak legacy ruleset, and document the gaps.

*Author:* [Your Name]  |  *Batch:* [Your Batch]  |  *Program:* Cybersecurity Training

## Overview
I loaded a deliberately weak "legacy" ruleset on an Ubuntu server and audited it with iptables listings and an Nmap scan. I then rebuilt the firewall with a default-deny policy and verified the result from an attacker VM.

## Lab Setup
| Host | Role | OS | IP |
|---|---|---|---|
| fw-server | Firewall / target | Ubuntu Server 22.04 | 192.168.56.10 |
| attacker | Testing | Kali Linux | 192.168.56.20 |
| workstation | Admin host | Ubuntu 22.04 | 192.168.56.5 |

Tools: iptables, ip6tables, Nmap, iptables-persistent, Bash

## What I Did
1. Recorded the baseline: OS, interface and listening services
2. Audited the legacy ruleset and checked IPv6
3. Ran a baseline Nmap scan (before hardening)
4. Backed up the rules, flushed them and set default policy DROP
5. Added loopback, stateful and invalid/malformed packet rules
6. Opened only HTTP/HTTPS, rate-limited ICMP, restricted SSH to the admin host, and added rate-limited logging
7. Added matching IPv6 rules
8. Verified with Nmap, curl, ping and ssh
9. Checked logs and rule counters
10. Saved the rules and ran the audit script

## Key Commands
bash
sudo iptables -P INPUT DROP
sudo iptables -I INPUT 1 -i lo -j ACCEPT
sudo iptables -I INPUT 2 -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
sudo iptables -A INPUT -p tcp -s 192.168.56.5 --dport 22 -m conntrack --ctstate NEW -j ACCEPT
sudo iptables -A INPUT -p tcp -m multiport --dports 80,443 -m conntrack --ctstate NEW -j ACCEPT
sudo iptables -A INPUT -m limit --limit 5/min -j LOG --log-prefix "FW-DROP: "


## Screenshots
![Legacy ruleset](screenshots/01-legacy-ruleset.png)
![Nmap before](screenshots/02-nmap-before.png)
![Final ruleset](screenshots/03-final-ruleset.png)
![Nmap after](screenshots/04-nmap-after.png)
![Audit script](screenshots/05-audit-script.png)

## Findings
| # | Finding | Severity |
|---|---|---|
| 1 | Default policy ACCEPT | High |
| 2 | MySQL (3306) open to any source | High |
| 3 | SSH open to any source | High |
| 4 | IPv6 unfiltered | Medium |
| 5 | Dev service (8080) exposed | Medium |
| 6 | Over-broad 10.0.0.0/8 allow rule | Medium |
| 7 | No logging or stateful rules | Medium |
| 8 | Unlimited ICMP | Low |
| 9 | Duplicate and shadowed rules | Low |
| 10 | No egress filtering (remaining) | Medium |

## Before vs After
| Control | Before | After |
|---|---|---|
| INPUT policy | ACCEPT | DROP |
| Open ports | [your result] | [your result] |
| SSH access | Any source | Admin host only |
| Logging | None | Rate-limited |

## Files
- Firewall_Rules_Audit_Project_Report.docx: full report
- legacy.rules: weak ruleset used for the audit
- fw-audit.sh: Bash audit script

## Future Scope
Egress filtering, SSH brute-force protection, nftables migration, central logging, Ansible-managed rules.
