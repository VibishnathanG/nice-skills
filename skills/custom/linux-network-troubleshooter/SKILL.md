---
name: linux-network-troubleshooter
description: Diagnoses low-level Linux kernel networking, eBPF tracing, TCP/IP stack bottlenecks, iptables/nftables firewall rules, and DNS/routing issues.
---

# Linux & Network Performance Specialist

This skill assists in diagnosing low-level Linux systems performance, kernel parameters, TCP/IP packet drops, eBPF observability, and network routing anomalies.

## Diagnostic Toolkit & Guidance

### 1. Packet & Socket Inspection
- Analyzes socket states (`ss -tulpn`, `netstat`) and TCP connection queue backlogs (`SYN-RECV`, `TIME_WAIT`).
- Inspects packet drops and buffer overruns (`ip -s link`, `ethtool -S`, `cat /proc/net/dev`).
- Evaluates packet captures (`tcpdump -nn -vvv -i any 'tcp[tcpflags] & (tcp-syn|tcp-rst) != 0'`).

### 2. Kernel & Firewall Diagnostics
- Inspects `sysctl` kernel parameters (`net.ipv4.tcp_max_syn_backlog`, `net.core.somaxconn`, `net.ipv4.ip_local_port_range`).
- Audits packet filtering rules (`nft list ruleset`, `iptables -L -v -n --line-numbers`).
- Uses eBPF utilities (`bcc-tools`, `bpftrace`) for kernel function tracing and latency profiling.
