#!/usr/bin/env bash
# Alerte si plus de 5 appels internationaux (destination 00...) dans l'heure
seuil=5
depuis=$(date -u -d "-1 hour" "+%Y-%m-%d %H:%M:%S")
nb=$(awk -F, -v d="$depuis" '{gsub(/"/, "", $3); gsub(/"/, "", $6); gsub(/"/, "", $10); if ($3 ~ /^00/ && $6 !~ /;2$/ && $10 >= d) n++} END {print n+0}' /var/log/asterisk/cdr-csv/Master.csv)
if [ "$nb" -gt "$seuil" ]; then
  logger -p local0.warning -t ALERTE-TOIP "Volume international anormal : $nb appels en 1 h (seuil $seuil)"
fi
