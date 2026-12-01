# Castellan SOC Module: Architecture (v0.1, draft)

## Purpose
A purple-team detection lab. Attacks are emulated from Kali against a deliberately vulnerable target, detected by Suricata, investigated in Splunk, and emitted as findings in a shared schema. Every detection is tested automatically in CI against a recorded packet capture.

## Scope
**In scope v1,** **Status:** In active development. Infrastructure complete (sensor, SIEM,
hardening, tuning); detection engineering and case study in progress.
- Suricata network IDS watching an isolated lab network
- Splunk ingestion of Suricata `eve.json` and a triage dashboard
- Five MITRE ATT&CK techniques emulated and detected
- Detection rules stored as code, each with a pcap and an automated test
- Sanitized case study of real inbound intrusion attempts against the home network, with GeoIP and passive OS enrichment

**Out of scope for v1:** 24/7 monitoring, host-based telemetry, automated response, the smart-home and utility modules of Castellan.

## Components

```mermaid
flowchart LR
    subgraph lab["Isolated host-only network (no route to home LAN or internet)"]
        K[Kali Linux<br/>attacker] -->|attack traffic| M[Metasploitable2<br/>target]
        S[Sensor VM<br/>Suricata + Splunk]
    end
    K -. mirrored traffic<br/>promiscuous mode .-> S
    M -. mirrored traffic .-> S
    S -->|eve.json| SPL[Splunk searches<br/>and dashboard]
    SPL --> F[Findings<br/>shared JSON schema]
```

| Component | Role | Resources |
|---|---|---|
| Kali Linux VM | Attack emulation (Nmap, Metasploit, Hydra) | 4 GB RAM |
| Metasploitable2 VM | Deliberately vulnerable target | 1 GB RAM |
| Sensor VM (Ubuntu Server 24.04) | Suricata IDS, Splunk | 4 vCPU, 8 GB RAM, 80 GB disk |

## Detection pipeline (CI)

```mermaid
flowchart LR
    P[pcap in repo] --> R[suricata -r<br/>offline replay]
    RU[rule in detections/] --> R
    R --> E[eve.json]
    E --> T[pytest: expected<br/>signature fired?]
    T --> V[findings validated<br/>against schema]
```

Every rule change runs against every pcap on GitHub's runners. A rule that stops firing, or a new rule that fires on the wrong capture, fails the build.

## Design decisions

| Decision | Choice | Why | Alternative considered |
|---|---|---|---|
| SIEM | Splunk | Most common SIEM in SOC job postings; Sigma converts cleanly to SPL | Wazuh, Elastic |
| Sensor layout | Suricata and Splunk on one VM | Simplest setup for a session-based lab on a single laptop | Separate sensor and SIEM VMs |
| Lab network | VirtualBox host-only | Target is never reachable from the home LAN or internet | Bridged to the Lab VLAN |
| Detection testing | Offline pcap replay in CI | Detections are verified without the lab running | Manual testing only |
| Output format | Shared findings schema | The future CIS v8 audit tool emits the same format, so results combine | Tool-specific output |

## Safety
- Metasploitable2 is never attached to a bridged or NAT adapter.
- Only lab-generated pcaps are committed. Real-world data goes through `docs/sanitization-plan.md` first.

## Open questions
- Splunk license: developer license vs. Splunk Free (Free disables scheduled alerts).
- Which five techniques are final (candidates: T1046, T1190, T1110, backdoor bind shell, a command-and-control callback).

## Lab addressing (static)

Both lab VMs use static addresses so detections and the sensor's BPF
filter stay valid across reboots and snapshot restores. DHCP leases on
the host-only network were reassigning addresses, which silently broke
HOME_NET and left the sensor "running but not detecting."

| Host | Address | Notes |
|---|---|---|
| Sensor (Suricata + Splunk) | 192.168.56.10/24 | netplan static; cloud-init network config disabled |
| Target (Metasploitable2) | 192.168.56.20/24 | /etc/network/interfaces static |

HOME_NET is pinned to 192.168.56.20/32 so Emerging Threats rules fire in
the external-to-home direction.

## Time handling

Suricata logs in UTC (eve.json timestamps end in +0000). Splunk is left
to display in UTC on purpose, matching SOC practice, so events line up
regardless of the analyst's local time or daylight-saving changes.

## Splunk Web transport

Splunk Web is served over plain HTTP. Acceptable because the sensor sits
on an isolated host-only network with no route to the home LAN or
internet. Enabling HTTPS on Splunk Web is on the hardening backlog.

## Out of scope for this module

The broader Castellan vision includes capabilities that are deliberately
NOT part of this SOC module, so the module stays focused and shippable.
The shared findings schema is the contract that lets these connect later.

- **Adversary attribution with a confidence score.** This module performs
  GeoIP/ASN/OS-fingerprint *enrichment* and MITRE ATT&CK mapping only.
  That is not attribution: naming a threat actor with a confidence level
  requires curated intel feeds and a scoring methodology, which this lab
  does not claim.
- **Automated network assessments triggered by incident reports.** Belongs
  to the separate CIS Controls v8 audit tool, which emits the same findings
  schema so results combine.
- **Automated data backups with integrity verification.** Belongs to the
  home-lab storage infrastructure. The only related control here is the
  data-integrity checking on the Splunk index, which hashes log data at
  ingestion.
- **Smart-home and utility/environmental monitoring.** Later Castellan
  phases, pending sensor hardware.
