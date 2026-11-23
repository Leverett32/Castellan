# Castellan SOC Module

A purple-team detection lab: attacks are emulated from Kali, detected by Suricata, investigated in Splunk, and every detection is tested automatically in CI against a recorded packet capture.

Part of **Castellan**, a home security operations platform. Findings use a shared schema so the upcoming CIS Controls v8 audit tool can feed into the same view.

## Status
In progress. Internal target: late November 2026 (re-baselined after a planned pause).

| Milestone | Status |
|---|---|
| Architecture, schema, sanitization plan | In progress |
| Suricata sensor on isolated lab | Not started |
| Splunk ingestion and dashboard | Not started |
| Five ATT&CK techniques emulated | Not started |
| Detection-as-code with CI pcap replay | Not started |
| Sanitized real-world case study | Not started |

## Repository layout
- `docs/`: architecture and sanitization plan
- `schema/`: shared findings schema, with valid and invalid examples
- `detections/`: Suricata, Sigma, and Splunk rules
- `pcaps/`: lab-generated captures used by CI
- `case-study/`: sanitized analysis of real inbound intrusion attempts
- `tests/`: automated checks run on every push

## Running the tests
```
pip install -r requirements.txt
pytest -v
```
