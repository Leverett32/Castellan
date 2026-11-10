# Detection Tuning

## Excluding the sensor's own management traffic

After Splunk ingestion came online, ~97% of alerts in a typical window
were "SURICATA HTTP Response excessive header repetition," triggered by
the analyst browsing Splunk Web over the monitored interface. These are
engine events and fire regardless of HOME_NET.

Decision: exclude the sensor's own management traffic at capture time
with a BPF filter, rather than suppress the signature. Suppressing the
rule would hide it for real traffic too; excluding management traffic
removes only what the sensor should not have been inspecting.

    af-packet (enp0s3):
      bpf-filter: "not (host 192.168.56.10 and port 8000)"

Result: self-generated noise dropped from [COUNT] alerts to 0 in a
comparable window, while scan alerts against the target still fired.
