#!/usr/bin/env bash
set -euo pipefail
source=/etc/unbound/cti-domaines.txt
zone=/etc/unbound/rpz.camtrust.lab.zone
{
    echo '$TTL 300'
    echo '@ SOA localhost. root.localhost. 1 3600 600 86400 300'
    echo ' NS localhost.'
    grep -Ev '^[[:space:]]*(#|$)' "$source" | while read -r d; do
        echo "$d CNAME ."
        echo "*.$d CNAME ."
    done
} > "$zone.tmp"
mv "$zone.tmp" "$zone"
unbound-control reload
