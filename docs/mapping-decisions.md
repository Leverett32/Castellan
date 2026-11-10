# Mapping Decisions: Suricata eve.json → Castellan Finding

Derived from the first real alert (ET SCAN Suspicious inbound to mySQL port 3306, sid 2010937).

| eve.json field | Finding field | Decision |
|---|---|---|
| `timestamp` (`...+0000`) | `timestamp` | Suricata's offset has no colon, which is not valid RFC 3339. Normalize to UTC with a `Z` suffix. |
| `alert.severity` (1–4, 1 = highest) | `severity` | 1 → high, 2 → medium, 3 → low, 4 → informational. Original value kept in `evidence.source_severity`. |
| `alert.metadata.signature_severity` | not mapped | ET's own label can disagree with the numeric severity (sid 2010937: numeric 2, label "Informational"). Numeric severity is used because every rule has it. |
| `alert.metadata` ATT&CK fields | `attack_techniques` | Many ET rules carry no ATT&CK metadata (sid 2010937 has none), so technique mapping is maintained by Castellan, not inherited from the rule. |
| `flow_id` | `evidence.flow_id` | Kept to group alerts from the same connection. |
| `alert.category` | `evidence.category` | Kept as-is. |
| `src_ip`, `dest_ip`, ports, `proto` | `network.*` | Sanitized per `sanitization-plan.md` before commit. |
| `in_iface`, `pkt_src`, `ip_v`, `flow.*` counters | not mapped | Sensor-internal detail; stays in raw logs. |
