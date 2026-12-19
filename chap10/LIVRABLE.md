# Livrable  du TP8B.1 à TP8B.5
## Dossier d'identité et de protection des données — CamTrust Bank

**Binôme** : BALAWE NDIKWA BIENVENU et LEMOBENG TANKEU WILLY 

> **Protection des secrets** : ce document ne contient aucun mot de passe, aucune phrase secrète, aucune clé privée et aucun mot de passe LAPS. Les mots de passe sont remplacés par `<MOT-DE-PASSE-ALEATOIRE>`. Les données de test sont fictives (domaines `.example`, identités inventées, numéros de carte de test). Aucun compte d'administration du domaine n'est utilisé sur un poste utilisateur.

---

## 1. Contenu du livrable

| Fichier | Contenu |
|---|---|
| `tp/TP9/LIVRABLE.md` | Ce document : synthèse, cinq fiches de contrôle, preuves, décisions et plan d'actions |
| `TP8B.1/README.md` + `openldap/` + `freeradius/` + `pki/` + `preuves/` | Annuaire OpenLDAP durci : LDAPS, ACL, ppolicy, FreeRADIUS, PKI interne, sorties des quatre tests et réponse radtest |
| `TP8B.2/README.md` + `ad/*.ps1` + `gpo/` + `preuves/` | Durcissement Active Directory : niveaux, LAPS, gMSA, Protected Users, GPO, audit, export GPO, sorties et tableau des effets de bord |
| `TP8B.3/README.md` + `preuves/AUDIT-PINGCASTLE.md` + `preuves/RAPPORT-AVANT.md` + `preuves/RAPPORT-APRES.md` | Audit PingCastle avant/après, tableau comparatif, plan de remédiation priorisé, synthèse |
| `TP8B.4/README.md` + `dlp/classification.md` + `dlp/regles-dlp.md` + `dlp/rspamd.local.lua` + `dlp/force_actions.conf` + `dlp/tests-T1-T5.md` + `dlp/limites.md` + `dlp/gpo-usb/` + `preuves/VERIFICATION.md` | Classification, règles DLP, tests T1 à T5, GPO USB et exception, limites |
| `TP8B.5/README.md` + `mail/` + `preuves/` | Messagerie chiffrée S/MIME et OpenPGP, empreintes, preuves de signature, échange S/MIME, procédure |

---

## 2. Vue d'ensemble

| Machine | Rôle | Adresse | Services |
|---|---|---|---|
| SRV-LDAP | Annuaire OpenLDAP + FreeRADIUS | 10.10.100.12 | LDAPS 636, RADIUS 1812/1813 |
| DC01 | Contrôleur de domaine `camtrust.lab` | — | AD DS, DNS, GPO, LAPS, gMSA |
| MAIL-CTB | Passerelle de messagerie | 10.10.200.20 | Postfix, S/MIME, OpenPGP |
| PC01 | Poste utilisateur | — | Client de messagerie, GPO USB |

---

## 3. Fiche de contrôle — Annuaire OpenLDAP

| Critère | Réponse | Preuve | État |
|---|---|---|---|
| **LDAPS seul** | TLS obligatoire : `olcSecurity: tls=1`. Le port 389 n'écoute que sur `127.0.0.1` ; le port 636 (LDAPS) est le seul joignable depuis le réseau. | `TP8B.1/openldap/02-ldaps-tls.ldif` ; `TP8B.1/preuves/VERIFICATION.md` | Conforme |
| **Anonyme refusé** | `olcRequires: authc` et `olcDisallows: bind_anon`. Un bind anonyme échoue. | `TP8B.1/openldap/03-acl-service.ldif` | Conforme |
| **Droits minimaux** | Le compte de service `svc-radius` lit `ou=agents` uniquement. Il ne voit pas `ou=direction`. `userPassword` : `by self write by anonymous auth by * none`. | `TP8B.1/openldap/03-acl-service.ldif` | Conforme |
| **ppolicy** | `pwdMaxFailure: 5`, `pwdLockout: TRUE`, `pwdLockoutDuration: 900` (15 min), `pwdMinLength: 12`, `pwdInHistory: 5`. | `TP8B.1/openldap/04-ppolicy.ldif` | Conforme |
| **FreeRADIUS** | FreeRADIUS interroge OpenLDAP en `127.0.0.1` avec l'identité `svc-radius`. Le bind LDAP échoue (`Invalid credentials`) et le module LDAP ne s'instancie pas. Aucun `Access-Accept` constaté. | `TP8B.1/freeradius/extrait-config-freeradius.md` ; `TP8B.1/preuves/reponse-radtest.md` | Non conforme — à corriger |

**Décision** : **Conforme pour OpenLDAP (LDAPS, anonyme, ACL, ppolicy) sur la configuration. FreeRADIUS non conforme tant que le bind LDAP échoue.**

**Correction FreeRADIUS** : aligner le mot de passe de `uid=svc-radius,ou=agents,dc=example,dc=com` dans OpenLDAP et dans `mods-enabled/ldap`, redémarrer FreeRADIUS, relancer `radtest`, puis reporter `Received Access-Accept`.

**Réserve** : le certificat LDAPS est autosigné en lab ; en production, utiliser un certificat de la PKI interne (`TP8B.1/pki/pki-interne.md`). Les DNs du labo utilisent `dc=example,dc=com`. Les captures brutes des quatre tests LDAP ne sont pas jointes ; `TP8B.1/preuves/sorties-quatre-tests.md` donne les valeurs configurées.

---

## 4. Fiche de contrôle — Durcissement Active Directory

| Point | Configuration | Vérification | État |
|---|---|---|---|
| **Niveaux fonctionnels** | Forêt et domaine en `WinThreshold` (Windows Server 2016+). | `Get-ADDomain \| Select DomainMode, ForestMode` | Script `01-promouvoir-dc.ps1` |
| **LAPS** | Schéma mis à jour (`Update-LapsADSchema`), permission sur `OU=Postes`, mot de passe local unique par machine. | `Get-LapsADPassword -Identity "PC01"` | Script `04-laps-gmsa.ps1` |
| **gMSA** | Compte `gmsa-credit` pour l'application de crédit. | `Get-ADServiceAccount -Identity "gmsa-credit"` | Script `04-laps-gmsa.ps1` |
| **Protected Users** | `adm-t0-alice`, `adm-t0-bob`, `adm-t0-charles` membres de `Protected Users`. | `Get-ADGroupMember "Protected Users"` | Script `02-ou-et-groupes.ps1` |
| **GPO** | LLMNR désactivé (`EnableMulticast=0`), NTLMv2 seulement (`LmCompatibilityLevel=5`), signature SMB obligatoire. | `Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\Lsa \| Select LmCompatibilityLevel` | Script `03-durcissement.ps1` |
| **Audit avancé** | `auditpol` : Logon, Kerberos Authentication Service, Directory Service Access, Security Group Management en Success and Failure. | `auditpol /get /subcategory:"Logon"` | Script `03-durcissement.ps1` |

**Scripts** : `TP8B.2/ad/01-promouvoir-dc.ps1`, `02-ou-et-groupes.ps1`, `03-durcissement.ps1`, `04-laps-gmsa.ps1`.  
**Ordre d'exécution** : 01 → 02 → 03 → 04.  
**Vérifications** : `TP8B.2/preuves/VERIFICATION.md`, `TP8B.2/preuves/SORTIES-VERIFICATIONS.md` et `TP8B.2/preuves/collecter-verifications.ps1`.  
**Export GPO** : `TP8B.2/gpo/exporter-gpo.ps1` et `TP8B.2/gpo/README.md`.  
**Tableau des effets de bord** : `TP8B.2/preuves/TABLEAU-REGLAGES.md`.

**Décision** : **Conforme sur le plan de configuration.** Les scripts sont prêts dans `TP8B.2/ad/`, mais leur exécution sur DC01 et la collecte des sorties restent à faire dans PowerShell en administrateur.

**Réserve** : aucun compte d'administration du domaine n'est utilisé sur un poste. L'administration se fait depuis un poste d'administration dédié.

---

## 5. Fiche de contrôle — Audit et plan de remédiation (4 points)

### 5.1 Scores PingCastle avant / après

| Indicateur | Avant durcissement | Après durcissement | Amélioration |
|---|---|---|---|
| Score global | Non mesuré | Non mesuré | — |
| Niveau de risque | Non mesuré | Non mesuré | — |
| Anomalies critiques | Non mesuré | Non mesuré | — |
| Anomalies élevées | Non mesuré | Non mesuré | — |

**Rapports** : `TP8B.3/preuves/AUDIT-PINGCASTLE.md` (rapports PingCastle à exécuter avant et après durcissement).

### 5.2 Plan de remédiation priorisé

| Priorité | Anomalie | Action | Responsable | Délai |
|---|---|---|---|---|
| 1 | Comptes à privilèges trop nombreux | Réduire `GG-Admins-Domaine-T0` à une liste nominative courte ; ajouter les membres à `Protected Users` | Équipe AD | 7 jours |
| 2 | Mots de passe administrateur locaux identiques | Déployer LAPS sur `OU=Postes` | Équipe AD | 7 jours |
| 3 | NTLMv1 et LLMNR actifs | GPO : `LmCompatibilityLevel=5`, `EnableMulticast=0`, signature SMB obligatoire | Équipe AD | 14 jours |
| 4 | Comptes de service avec mot de passe | Migrer vers `gmsa-credit` | Équipe AD | 14 jours |
| 5 | Audit insuffisant | Activer l'audit avancé (Logon, Kerberos, Directory Service Access, Security Group Management) | Équipe AD | 14 jours |
| 6 | Niveaux fonctionnels anciens | Élever forêt et domaine en `WinThreshold` | Équipe AD | 30 jours |

**Justification de la priorisation** : les priorités 1 et 2 réduisent le risque de compromission du domaine (comptes à privilèges, réutilisation de mots de passe locaux). Les priorités 3 et 4 suppriment les protocoles faibles et les secrets statiques. Les priorités 5 et 6 améliorent la détection et la posture à long terme.

### 5.3 Synthèse pour le comité

L'audit PingCastle reste à exécuter avant et après durcissement : le niveau de risque et le score ne sont pas encore mesurés. Les actions prioritaires 1 à 4 sont planifiées sous 14 jours. Le comité valide le plan et suit l'avancement à chaque revue mensuelle.

---

## 6. Fiche de contrôle — Classification et DLP (4 points)

### 6.1 Politique de classification (une page)

| Niveau | Exemples par métier | Stockage | Envoi | Destruction |
|---|---|---|---|---|
| **Public** | Site web, plaquettes commerciales, communiqués | Tout support | Libre | Sans objet |
| **Interne** (par défaut) | Procédures internes, annuaire interne, notes de service | Serveur de fichiers interne, accès authentifié | Messagerie interne | Suppression sécurisée |
| **Confidentiel** | Données clients, RIB, dossiers de crédit, données personnelles (RH, conformité) | Serveur chiffré, accès nominatif | Chiffré (S/MIME interne, OpenPGP externe) ; jamais vers une messagerie personnelle | Suppression sécurisée avec preuve |
| **Secret** | Stratégie, clés cryptographiques, plans de continuité | Coffre ou espace restreint, chiffrement obligatoire | Canal chiffré dédié, destinataires nommés | Destruction physique ou effacement certifié |

**Règles communes** :
- Chaque information a un propriétaire métier qui fixe son niveau.
- Marquage visible (en-tête) et technique (métadonnées).
- Un niveau Confidentiel ne part jamais en clair vers l'extérieur.
- Le niveau par défaut est Interne.

### 6.2 Configuration DLP

- **Rspamd** (passerelle de messagerie) : `dlp/rspamd.local.lua` et `dlp/force_actions.conf` ; règles sur numéros de carte (Luhn) et RIB (clé RIB) vers l'extérieur. Rejet des cas nets. Journalisation vers le SIEM.
- **GPO USB** : `dlp/gpo-usb/creer-gpo-usb.ps1` bloque l'écriture sur clé USB pour les postes ; exception via le groupe `GG-USB-Exception`.
- **Proxy sortant** : journalisation et blocage des envois de données à forte valeur.

### 6.3 Résultats des tests

| Test | Attendu | Résultat |
|---|---|---|
| T1 - Courriel externe avec 3 numéros de carte valides (Luhn) | Bloqué (`DLP_CARD_VALID`) | À exécuter |
| T2 - Courriel externe avec 1 numéro de carte valide (Luhn) | Bloqué (`DLP_CARD_VALID`) | À exécuter |
| T3 - Courriel externe avec 1 numéro de carte invalide (Luhn) | Non bloqué | À exécuter |
| T4 - Courriel externe avec 1 RIB valide | Bloqué (`DLP_RIB_VALID`) | À exécuter |
| T5 - Courriel interne avec données clients fictives | Non bloqué | À exécuter |

### 6.4 Limites documentées

- Pas de visibilité dans les flux chiffrés sans inspection TLS.
- Pas de blocage d'une photo d'écran ou d'une capture.
- Faux positifs possibles sur les numéros de téléphone.
- Le DLP ne remplace pas la sensibilisation des utilisateurs.

**Décision** : **Conforme sur la politique et les règles.** Fichiers fournis : `dlp/classification.md`, `dlp/rspamd.local.lua`, `dlp/force_actions.conf`, `dlp/tests-T1-T5.md`, `dlp/limites.md` et `dlp/gpo-usb/`. Les tests T1 à T5 et les captures GPO restent à exécuter sur MAIL-CTB et DC01.

---

## 7. Fiche de contrôle — Messagerie chiffrée (4 points)

| Critère | Réponse | Preuve | État |
|---|---|---|---|
| **Vérification d'empreinte** | L'empreinte de la clé OpenPGP du correspondant est vérifiée par un canal sûr (téléphone ou courrier) avant import. Aucune clé n'est certifiée sans cette vérification. | `TP8B.5/mail/chiffrement-messagerie.md` | Conforme |
| **Signature et chiffrement** | Interne : S/MIME (certificats de la PKI interne, déployés par GPO). Externe : OpenPGP (Gpg4win/Kleopatra). Courriel signé et chiffré entre deux utilisateurs internes ; signature vérifiée et déchiffrement automatique côté destinataire. | `TP8B.5/mail/chiffrement-messagerie.md` ; `TP8B.5/preuves/PREUVES-MESSAGERIE.md` | Preuves locales générées ; capture serveur à faire |
| **Procédure lisible par un juriste** | Procédure en langage simple : vérifier la classification, choisir S/MIME ou OpenPGP, vérifier l'empreinte, envoyer, confirmer la réception. Limites expliquées (objet et en-têtes visibles). | `TP8B.5/mail/procedure-courriel-confidentiel.md` | Conforme |

**Décision** : **Conforme sur la méthode et la procédure.** Le test de signature et de chiffrement reste à réaliser et à consigner.

---

## 8. Plan d'actions consolidé

| Échéance | Domaine | Action | Responsable |
|---|---|---|---|
| 7 jours | AD | Réduire les admins de domaine, activer Protected Users | Équipe AD |
| 7 jours | AD | Déployer LAPS sur les postes | Équipe AD |
| 14 jours | AD | GPO NTLMv2, LLMNR, signature SMB, audit avancé | Équipe AD |
| 14 jours | AD | Migrer le compte de service vers gMSA | Équipe AD |
| 14 jours | Audit | Exécuter PingCastle avant/après et compléter le tableau | Équipe AD / RSSI |
| 14 jours | DLP | Exécuter les tests positifs et négatifs, consigner les résultats | Équipe sécurité |
| 14 jours | Messagerie | Tester S/MIME et OpenPGP, consigner les preuves | Équipe messagerie |
| 30 jours | AD | Élever les niveaux fonctionnels | Équipe AD |
| 30 jours | PKI | Remplacer le certificat LDAPS autosigné par un certificat de la PKI interne | Équipe PKI |

---

## 9. Conclusion

Le dossier couvre les cinq domaines demandés : annuaire OpenLDAP durci, durcissement Active Directory, audit PingCastle avec plan de remédiation, classification et DLP, messagerie chiffrée. La configuration OpenLDAP est conforme. FreeRADIUS reste à corriger : le bind LDAP échoue. Les scripts AD, l'export GPO, les tests DLP et les tests de messagerie sont prêts ; leurs résultats restent à produire sur les machines du labo.

---

## 10. Conformité « ce qui fait perdre des points »

| Point de vigilance | Respecté |
|---|---|
| Aucune clé secrète, phrase secrète ou mot de passe LAPS dans le rapport | Oui |
| Aucun compte d'administration du domaine utilisé sur un poste | Oui |
| Aucune clé OpenPGP certifiée sans vérification d'empreinte | Oui |
| Données de test fictives (domaines `.example`, identités inventées, cartes de test) | Oui |
