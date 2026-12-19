# Création de l'arborescence d'OU et des groupes de niveau 0

$base = "DC=camtrust,DC=lab"

New-ADOrganizationalUnit -Name "Niveau0" -Path $base
New-ADOrganizationalUnit -Name "Serveurs" -Path $base
New-ADOrganizationalUnit -Name "Postes" -Path $base
New-ADOrganizationalUnit -Name "Comptes-service" -Path $base
New-ADOrganizationalUnit -Name "Utilisateurs" -Path $base

# Groupes à privilèges (liste courte, nominative)
New-ADGroup -Name "GG-Admins-Domaine-T0" -GroupScope Global -Path "OU=Niveau0,$base"
Add-ADGroupMember -Identity "GG-Admins-Domaine-T0" -Members "adm-t0-alice","adm-t0-bob","adm-t0-charles"

# Groupe Protected Users
Add-ADGroupMember -Identity "Protected Users" -Members "adm-t0-alice","adm-t0-bob","adm-t0-charles"
