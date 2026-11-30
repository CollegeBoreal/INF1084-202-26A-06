. C:\Scripts\bootstrap.ps1

# Default Domain Controllers Policy
$gpoId = "{6AC1786C-016F-11D2-945F-00C04FB984F9}"
$base  = "C:\Windows\SYSVOL\sysvol\$domainName\Policies\$gpoId"
$inf   = "$base\MACHINE\Microsoft\Windows NT\SecEdit\GptTmpl.inf"
$ini   = "$base\GPT.INI"
$sid   = (Get-ADGroup Students).SID.Value

# Ajouter Students a "Allow log on through Remote Desktop Services"
$txt = Get-Content $inf -Encoding Unicode
if (-not ($txt -match [regex]::Escape($sid))) {
    $txt = $txt -replace '^(SeRemoteInteractiveLogonRight\s*=.*)$', "`$1,*$sid"
    Set-Content -Path $inf -Value $txt -Encoding Unicode

    # Augmenter la version de la GPO pour que le changement soit applique
    $ver = [int](Select-String -Path $ini -Pattern '^Version=(\d+)').Matches[0].Groups[1].Value
    $new = $ver + 1
    (Get-Content $ini) -replace '^Version=\d+', "Version=$new" | Set-Content -Path $ini -Encoding ASCII
    Set-ADObject -Identity "CN=$gpoId,CN=Policies,CN=System,DC=$netbiosName,DC=local" -Replace @{versionNumber=$new}
}

gpupdate /force
