# Vérifications TP8B.1

## Active Directory

```powershell
# Vérifier le niveau fonctionnel
Get-ADDomain | Select DomainMode, ForestMode

# Vérifier les membres des groupes à privilèges
Get-ADGroupMember "Domain Admins"

# Vérifier LAPS
Get-LapsADPassword -Identity "PC01"  # doit renvoyer un mot de passe unique

# Vérifier NTLMv1 désactivé
Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\Lsa | Select LmCompatibilityLevel
```

## OpenLDAP

```bash
# Vérifier LDAPS
ldapsearch -H ldaps://127.0.0.1 -x -b "dc=camtrust,dc=lab" -s base

# Vérifier l'accès anonyme refusé
ldapsearch -H ldap://127.0.0.1 -x -b "dc=camtrust,dc=lab" -s base  # doit échouer

# Vérifier la ppolicy
ldapsearch -H ldaps://127.0.0.1 -D "cn=admin,dc=camtrust,dc=lab" -w secret -b "cn=default,ou=policies,dc=camtrust,dc=lab"
```

## Messagerie

```bash
# Vérifier TLS
openssl s_client -connect mail.camtrust.lab:25 -starttls smtp

# Vérifier S/MIME : envoyer un courriel signé et chiffré, vérifier côté destinataire
```

## DLP

- Envoyer un courriel contenant un numéro de carte vers l'extérieur : doit être bloqué ou marqué.
- Vérifier les journaux du proxy et de la passerelle de messagerie.
