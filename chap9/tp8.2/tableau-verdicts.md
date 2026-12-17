# Tableau comparatif des verdicts (étape 5)

| Cas | Expéditeur / IP source | SPF | DKIM | DMARC | Score / Action Rspamd | X-Spam | Verdict |
|---|---|---|---|---|---|---|---|
| 1 — Envoi légitime | `alice@camtrust.lab` depuis 10.10.200.20 (MAIL-CTB) | `pass` (ip4:10.10.200.20) | `pass` header.d=camtrust.lab header.s=s2026 | `pass` (policy=quarantine) | 3.20 / `no action` | absent (`X-Spam-Status: No`) | Accepté |
| 2 — Envoi usurpé n° 2 | `alice@camtrust.lab` depuis 10.10.100.10 (SRV-DNS), sans DKIM | `fail` (10.10.100.10 non autorisé) | `none` | `fail` reason="No valid SPF, No valid DKIM" (policy=quarantine) | 7.30 / `add header` | `X-Spam: Yes` | Marqué puis livré |
| 3 — Hameçonnage « Mobile Money » | `service@mtn-mobilemoney.cam` depuis 10.10.100.10, Reply-To collect@evil-domain.com | `none` | `none` | `none` | 7.30 / `add header` | `X-Spam: Yes` | Marqué puis livré |

- Cas 1 : les 3 contrôles passent, DMARC aligné (From = DKIM d= = SPF mailfrom).
- Cas 2 : SPF échoue (10.10.100.10 hors SPF), DKIM absent, DMARC échoue, Rspamd ajoute `X-Spam: Yes`.
- Cas 3 : domaine inconnu du DNS, décalage Reply-To / From, pas de MX sur le domaine expéditeur.
