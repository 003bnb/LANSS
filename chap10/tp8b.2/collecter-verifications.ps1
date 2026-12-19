# TP8B.2 - Collecte des sorties de verification AD
# A executer sur DC01 dans une console PowerShell administrateur.

$out = "C:\Users\Public\TP8B.2\sorties-verifications.txt"
$dir = Split-Path $out
New-Item -ItemType Directory -Path $dir -Force | Out-Null

Start-Transcript -Path $out -Force

Write-Host "=== Niveaux fonctionnels ==="
Get-ADDomain | Select-Object DomainMode, ForestMode | Format-List

Write-Host "=== LAPS ==="
Get-Command Get-LapsADPassword -ErrorAction SilentlyContinue | Out-Null
if ($?) { Get-LapsADPassword -Identity "PC01" -AsPlainText | Select-Object ComputerName, WhenChanged }
else { Write-Host "Module LAPS absent ou commande indisponible" }

Write-Host "=== gMSA ==="
Get-ADServiceAccount -Identity "gmsa-credit" -ErrorAction SilentlyContinue |
    Select-Object Name, Enabled, DNSHostName

Write-Host "=== Protected Users ==="
Get-ADGroupMember "Protected Users" | Select-Object Name, SamAccountName

Write-Host "=== NTLMv1 / LM ==="
Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa" |
    Select-Object LmCompatibilityLevel

Write-Host "=== LLMNR ==="
Get-ItemProperty "HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient" -ErrorAction SilentlyContinue |
    Select-Object EnableMulticast

Write-Host "=== Signature SMB ==="
Get-SmbServerConfiguration | Select-Object RequireSecuritySignature, EnableSecuritySignature

Write-Host "=== Audit avance ==="
auditpol /get /subcategory:"Logon"
auditpol /get /subcategory:"Kerberos Authentication Service"
auditpol /get /subcategory:"Directory Service Access"
auditpol /get /subcategory:"Security Group Management"

Write-Host "=== OUs ==="
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName

Write-Host "=== Groupe GG-Admins-Domaine-T0 ==="
Get-ADGroupMember "GG-Admins-Domaine-T0" -ErrorAction SilentlyContinue |
    Select-Object Name, SamAccountName

Stop-Transcript
