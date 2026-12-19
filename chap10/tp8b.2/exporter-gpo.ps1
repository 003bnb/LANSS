# TP8B.2 - Export des GPO du domaine camtrust.lab
# A executer sur DC01 dans une console PowerShell administrateur.

$out = "C:\Users\Public\TP8B.2\export-GPO"
New-Item -ItemType Directory -Path $out -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $out "backup") -Force | Out-Null

Import-Module GroupPolicy

Get-GPO -All | ForEach-Object {
    $safe = ($_.DisplayName -replace '[^\w\-]', '_')
    Get-GPOReport -Guid $_.Id -ReportType Html -Path (Join-Path $out "$safe.html")
    Get-GPOReport -Guid $_.Id -ReportType Xml  -Path (Join-Path $out "$safe.xml")
}

Backup-GPO -All -Path (Join-Path $out "backup") -Comment "TP8B.2"

Get-ChildItem $out -Recurse | Select-Object FullName, Length
