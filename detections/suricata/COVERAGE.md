# Detection Coverage (ATT&CK)

| SID | Technique | Name | Fixture pcap | ET Open result | Castellan rule |
|---|---|---|---|---|---|
| (ET) | T1046 | Network Service Discovery (Nmap) | nmap-sV-sC.pcap | ✅ Alerted | relies on ET |
| 92000010 | T1190 | Exploit Public-Facing App (vsftpd 2.3.4 backdoor) | vsftpd-backdoor.pcap | ❌ No alert | custom |
| 92000020 | T1110 | Brute Force (SSH / Hydra) | hydra-ssh-bruteforce.pcap | ❌ No alert (flows only) | custom |

Finding: of 3 emulated techniques the stock ruleset caught 1. The two custom
rules close the gap for the other two, each tested against its pcap in CI.
