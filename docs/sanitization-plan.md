# Sanitization Plan

Nothing leaves the lab or the home network into this repo, the website, or LinkedIn without passing these rules.

## What gets replaced

| Data | Replace with | Method |
|---|---|---|
| Public attacker IPs | Addresses from RFC 5737 documentation ranges (192.0.2.0/24, 198.51.100.0/24, 203.0.113.0/24) | Consistent mapping: the same real IP always becomes the same fake IP, so attack patterns stay analyzable |
| Home WAN IP | A fixed documentation address, labeled "home WAN" | Single substitution |
| Internal subnets and hosts | Logical zone names (lab, trusted, iot) and documentation addresses | Consistent mapping |
| MAC addresses | Randomized, locally administered MACs | Consistent mapping |
| SSIDs, hostnames, usernames | Generic labels (ssid-trusted, host-01) | Consistent mapping |
| Timestamps | Kept as-is (dates are not identifying on their own) | None |

## What gets kept
- Country and ASN from GeoIP enrichment (aggregate, not identifying)
- Passive OS fingerprints from p0f
- Ports, protocols, signatures, and packet timing

## Process
1. Raw data stays in `data/raw/`, which is excluded by `.gitignore`.
2. A sanitizer script applies the mappings above and writes to a separate folder.
3. The mapping table itself is never committed.
4. Before publishing, grep the output for any address outside the documentation ranges and any MAC from the original capture. Anything found blocks publication.
5. Every published finding carries `"sanitized": true`, and CI rejects findings without it.

## Wording
Enrichment describes where traffic appears to originate and what OS it resembles. It is not attribution, and the write-up will not name or imply a specific actor.
