# Tableau de tests — TP8.3

| Test | Commande ou action | Attendu | Résultat observé |
|---|---|---|---|
| Enregistrement 1001 | `asterisk -rx 'pjsip show contacts'` après REGISTER TLS | 1001 joignable en `transport=tls` | `1001/sip:1001@10.10.100.70:5061;transport=tls` — OK (`SIP/2.0 200 OK`) |
| Enregistrement 1002 | idem avec 1002 | 1002 joignable en `transport=tls` | `1002/sip:1002@10.10.100.70:5061;transport=tls` — OK |
| Plus de SIP en clair | `ss -ulnp \| grep 5060` et `ss -tlnp \| grep 506` | rien sur 5060 ; 5061 en écoute | aucun UDP 5060 ; `LISTEN 10.10.100.70:5061` (asterisk) — OK |
| Transport TLS | `openssl s_client -connect 10.10.100.70:5061` | certificat `pbx.camtrust.lab` | CN=pbx.camtrust.lab, SAN DNS:pbx.camtrust.lab, IP:10.10.100.70 — OK |
| Voix chiffrée | REGISTER TLS 1001 puis INVITE vers `sip:600@pbx.camtrust.lab` avec SDP `RTP/SAVP` + `a=crypto:1 AES_CM_128_HMAC_SHA1_80` | appel établi en SRTP | `SIP/2.0 200 OK` avec `m=audio 14888 RTP/SAVP 8 0` et `a=crypto:1 AES_CM_128_HMAC_SHA1_80 ...` ; canal `PJSIP/1001-00000000` en état `Up` sur `600` (`Echo`) ; CDR `1001→600 ANSWERED 32 s` ; `BYE` → `200 OK` — OK |
| International refusé au 1001 | appel `00133612345678` contexte `poste-standard` | `ALERTE-TOIP international non autorise` | `WARNING ... ALERTE-TOIP international non autorise poste= dest=00133612345678` — OK |
| International autorisé au 1002 (heures ouvrées) | appel `00133612345678` contexte `poste-international`, 07:40 CET | `TOIP international autorise` | `NOTICE ... TOIP international autorise poste= dest=00133612345678` — OK |
| Hors horaire | même appel à 01:40 (heure locale changée temporairement) | refus + alerte | `WARNING ... ALERTE-TOIP international hors horaire refuse poste= dest=00133612345678` — OK |
| Alerte de volume | 6 appels vers `00...` puis script | alerte si > 5 appels | `ALERTE envoyee : 9 appels` et dans `/var/log/syslog` : `ALERTE-TOIP: Volume international anormal : 9 appels en 1 h (seuil 5)` — OK |
| Planification alerte | `/etc/cron.d/toip` | toutes les 10 min | `CRON[...]: (root) CMD (/usr/local/sbin/alerte-international.sh)` dans syslog — OK |
| fail2ban après 5 échecs | 5 REGISTER mauvais mot de passe depuis 10.10.100.50 | IP bannie | 5 réponses `401 Unauthorized`, puis `Currently banned: 1`, `Banned IP list: 10.10.100.50` et règle nftables — OK (débannie et alias supprimé ensuite) |

Note : le test SRTP a été fait avec un client SIP-TLS scripté (Python) qui négocie SDES-SRTP ; Linphone n'est pas accessible sur PC-ADMIN (seul RDP répond). Les médias SRTP ont été négociés et acceptés par Asterisk, mais aucun paquet audio n'a été écouté. Les numéros internationaux ont été testés par des canaux `Local` dans les contextes `poste-standard` et `poste-international` (aucun opérateur dans le lab) ; le champ `poste=` est vide pour ces canaux `Local`.
