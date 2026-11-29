# Firewall-Rules-Audi
Firewall Rules Audit and Security Assessment using Windows 11

1. Project Title

Firewall Rules Audit and Security Assessment Using Windows 11

2. Introduction

A firewall is an important network security component that monitors and controls incoming and outgoing network traffic based on predefined security rules.

This project focuses on auditing Windows Defender Firewall rules to identify potentially risky configurations and improve system security.

3. Project Objective

- To understand Windows Firewall configuration.
- To examine inbound and outbound firewall rules.
- To identify unnecessary or potentially risky rules.
- To analyze open ports and network protocols.
- To recommend security improvements.
- To verify firewall security settings.

4. Tools and Technologies

- Operating System: Windows 11
- Windows Defender Firewall
- Windows PowerShell
- Nmap (optional)
- Wireshark (optional)

5. Project Methodology

1. Check Windows Firewall status.
2. Collect existing firewall rules.
3. Examine inbound and outbound rules.
4. Analyze enabled and disabled rules.
5. Review allowed ports and protocols.
6. Identify potentially risky configurations.
7. Prepare security recommendations.
8. Verify the improved configuration.

6. Firewall Audit Commands

Check firewall profiles:

Get-NetFirewallProfile

Display firewall rules:

Get-NetFirewallRule

Display enabled firewall rules:

Get-NetFirewallRule -Enabled True

Display inbound rules:

Get-NetFirewallRule -Direction Inbound

Display outbound rules:

Get-NetFirewallRule -Direction Outbound

7. Expected Results

- Understanding of Windows Firewall configuration.
- Identification of potentially risky firewall rules.
- Better understanding of network security.
- Improved firewall security recommendations.
- Documentation of audit findings.

8. Conclusion

This project demonstrates the importance of firewall auditing in cybersecurity. By examining firewall rules and identifying potentially unsafe configurations, organizations and individual users can improve their network security.

9. Project Status

Practical implementation in progress.

10. Author
    Cybersecurity Student Project

Cybersecurity Student Project
