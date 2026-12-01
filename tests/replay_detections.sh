#!/usr/bin/env bash
# Replay each attack pcap through Suricata offline and assert the expected
# custom signature fires. Checks fast.log (always written) not eve.json.
set -uo pipefail

RULES="detections/suricata/local.rules"
PCAP_DIR="pcaps"
HOME_NET="[192.168.56.20/32]"

declare -a CASES=(
  "vsftpd-backdoor.pcap:92000010"
  "hydra-ssh-bruteforce.pcap:92000020"
)

fail=0
for case in "${CASES[@]}"; do
  pcap="${case%%:*}"
  sid="${case##*:}"
  logdir="$(mktemp -d)"

  suricata -r "$PCAP_DIR/$pcap" \
           -S "$RULES" \
           --set vars.address-groups.HOME_NET="$HOME_NET" \
           --set vars.address-groups.EXTERNAL_NET="!$HOME_NET" \
           -l "$logdir" >/dev/null 2>&1 || true

  if grep -q ":$sid:" "$logdir/fast.log" 2>/dev/null; then
    hits=$(grep -c ":$sid:" "$logdir/fast.log")
    echo "PASS  $pcap -> sid $sid fired ($hits alert(s))"
  else
    echo "FAIL  $pcap -> sid $sid did NOT fire"
    echo "----- fast.log -----"
    cat "$logdir/fast.log" 2>/dev/null || echo "(no fast.log produced)"
    echo "--------------------"
    fail=1
  fi
  rm -rf "$logdir"
done

exit $fail
