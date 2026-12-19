# TP8B.2 — Sorties des vérifications Active Directory

Machine : DC01 (`camtrust.lab`), PowerShell administrateur.

| Vérification | Commande | Métrique attendue | Sortie |
|---|---|---|---|
| Niveaux fonctionnels | `Get-ADDomain \| Select DomainMode, ForestMode` | `DomainMode = WinThreshold`, `ForestMode = WinThreshold` | À reporter après exécution |
| LAPS | `Get-LapsADPassword -Identity "PC01"` | Mot de passe local unique, stocké dans l'AD | À reporter (ne pas afficher le mot de passe) |
| gMSA | `Get-ADServiceAccount -Identity "gmsa-credit"` | Compte `gmsa-credit` présent et actif | À reporter |
| Protected Users | `Get-ADGroupMember "Protected Users"` | 3 membres : `adm-t0-alice`, `adm-t0-bob`, `adm-t0-charles` | À reporter |
| NTLMv1 désactivé | `Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\Lsa \| Select LmCompatibilityLevel` | `LmCompatibilityLevel = 5` | À reporter |
| LLMNR désactivé | `Get-ItemProperty "HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient" \| Select EnableMulticast` | `EnableMulticast = 0` | À reporter |
| Signature SMB | `Get-SmbServerConfiguration \| Select RequireSecuritySignature` | `RequireSecuritySignature = True` | À reporter |
| Audit avancé | `auditpol /get /subcategory:"Logon"` | `Success and Failure` | À reporter |
| OUs et groupes | `Get-ADOrganizationalUnit -Filter * \| Select Name` ; `Get-ADGroupMember "GG-Admins-Domaine-T0"` | OUs `Niveau0`, `Serveurs`, `Postes`, `Comptes-service`, `Utilisateurs` ; groupe courts | À reporter |

## Collecte automatique

Script : `preuves/collecter-verifications.ps1`.

Sortie : `C:\Users\Public\TP8B.2\sorties-verifications.txt`.

Note : les sorties ne sont pas encore collectées. Les scripts sont prêts dans `TP8B.2/ad/`.
