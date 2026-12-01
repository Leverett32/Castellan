#!/usr/bin/env bash
# Replay each attack pcap through Suricata offline and assert the expected
# custom signature fires. Runs locally and in CI.
set -euo pipefail

RULES="detections/suricata/local.rules"
PCAP_DIR="pcaps"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# pcap:expected_sid pairs
declare -a CASES=(
  "vsftpd-backdoor.pcap:92000010"
  "hydra-ssh-bruteforce.pcap:92000020"
)

# HOME_NET must match the target so the rules' direction evaluates.
HOME_NET="[192.168.56.20/32]"

fail=0
for case in "${CASES[@]}"; do
  pcap="${case%%:*}"
  sid="${case##*:}"
  logdir="$WORK/$sid"
  mkdir -p "$logdir"

  suricata -r "$PCAP_DIR/$pcap" \
           -S "$RULES" \
           --set vars.address-groups.HOME_NET="$HOME_NET" \
           --set vars.address-groups.EXTERNAL_NET="!$HOME_NET" \
           -l "$logdir" >/dev/null 2>&1 || true

  if grep -q "\"signature_id\":$sid" "$logdir/eve.json" 2>/dev/null; then
    echo "PASS  $pcap -> sid $sid fired"
  else
    echo "FAIL  $pcap -> sid $sid did NOT fire"
    fail=1
  fi
done

exit $fail
