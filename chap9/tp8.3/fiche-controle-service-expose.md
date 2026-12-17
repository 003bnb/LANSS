# Fiche de contrôle « service exposé » — TP8.3

| Point de contrôle | Exigence | État sur SRV-PBX | Preuve |
|---|---|---|---|
| Surface d'écoute | Aucun SIP en clair ; seul le port TLS | OK : 5061/TLS uniquement, chan_sip désactivé | `ss -ulnp \| grep 5060` vide ; `ss -tlnp \| grep 506` → 5061 |
| Chiffrement du signal | SIP-TLS (TLS 1.2), certificat à CN/SAN corrects | OK : `method=tlsv1_2`, CN=pbx.camtrust.lab, SAN DNS+IP | `openssl s_client` ; `pjsip show transports` |
| Confiance du certificat | Autosigné en lab, PKI interne en production | Limite connue : certificat autosigné, à remplacer en production | §1 |
| Chiffrement des médias | SRTP obligatoire | OK : appel 600 établi en `RTP/SAVP` + `a=crypto` (SDES), CDR ANSWERED | §2 et §6 |
| Authentification | Mot de passe aléatoire long par poste, `max_contacts=1` | OK | `pjsip.conf` (masqué) |
| Cloisonnement des droits | 1001 sans international ; 1002 international limité aux heures ouvrées | OK | §3 et journal ALERTE-TOIP |
| Journalisation | Événements `security` dans messages.log, CDR activés | OK | `logger.conf`, `/var/log/asterisk/messages.log`, `cdr-csv/Master.csv` |
| Supervision des appels | Alerte volume international toutes les 10 min | OK, testée | §4, syslog |
| Protection contre le bourrage | fail2ban : 5 échecs → bannissement 1 h | OK, testé (10.10.100.50) | `fail2ban-client status asterisk` |
| Administration | SSH exposé sur 0.0.0.0:22 | Point d'attention : restreindre SSH aux administrateurs / réseau d'admin | `ss -tlnp \| grep :22` |
| Mises à jour | Patches de sécurité | À suivre (Ubuntu 24.04, `unattended-upgrades` à activer) | — |
| Transfert des journaux | Envoi vers le SIEM comme au TP8.1 | À faire si le SIEM est déployé | — |
