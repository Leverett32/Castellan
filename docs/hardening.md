# Sensor Hardening

## Service accounts reduced to least privilege

The Suricata package reused the interactive install account to run the
service: UID 1000, an interactive shell, and membership in sudo, lxd, and
adm. A process that parses hostile network traffic should never run with
rights to become root, and lxd membership is root-equivalent on its own.

| Check | Before | After |
|---|---|---|
| Groups | sudo, lxd, adm, cdrom, dip, plugdev, users | suricata, users |
| Shell | /bin/bash | /usr/sbin/nologin |
| Password | active | locked |
| Service runs as | suricata (with those groups) | suricata (stripped) |

Splunk was likewise prevented from running as root and is run under a
dedicated, unprivileged splunk account. Splunk reads Suricata logs
through membership in the suricata group, not by loosening file
permissions.

Verification: `id suricata` shows only suricata and users; the process
runs as suricata; the engine starts cleanly.

## Control-socket directory

After dropping privileges, Suricata could no longer create its control
socket under /run/suricata (root-owned, wiped each boot). Fixed with a
systemd-tmpfiles rule so the directory is recreated at boot, owned by
suricata, rather than loosening permissions or recreating it by hand:

    /etc/tmpfiles.d/suricata.conf
    d /run/suricata 0750 suricata suricata -
