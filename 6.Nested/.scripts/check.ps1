# --------------------------------------
# Validation INF1084
# Infrastructure AD DS / DNS / Hyper-V
# --------------------------------------

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$PSDefaultParameterValues['Set-Content:Encoding'] = 'utf8'

# --------------------------------------
# Charger les étudiants
# --------------------------------------

. ../.scripts/students.ps1

if (-not $SERVERS) {
    Write-Host "La variable `$SERVERS n'a pas été trouvée." -ForegroundColor Red
    exit
}

# --------------------------------------
# README
# --------------------------------------

$timestamp = Get-Date -Format "dd-MM-yyyy HH:mm"

$md = @()

$md += "# Vérification INF1084"
$md += ""
$md += "Validation automatique de l'infrastructure Active Directory et Hyper-V."
$md += ""
$md += "## Légende"
$md += ""
$md += "| Symbole | Signification |"
$md += "|----------|-------------|"
$md += "| :heavy_check_mark: | Élément conforme |"
$md += "| :x: | Élément non conforme |"
$md += "| :no_entry: | Connexion impossible |"
$md += "| :tada: | Tous les critères sont validés |"
$md += ""
$md += "## Résultats"
$md += ""
$md += "| # | Étudiant | Serveur | WinRM | AD DS | DNS | NAT | Hyper-V | Domaine | Résultat |"
$md += "|---|----------|---------|-------|-------|-----|-----|---------|---------|----------|"

# --------------------------------------
# Validation
# --------------------------------------

$SuccessCount = 0
$Counter = 1

foreach ($ServerIP in $SERVERS) {

    $parts = $STUDENTS[$Counter - 1] -split '\|'

    $StudentID = $parts[0]

    Write-Host ""
    Write-Host "Validation de $StudentID sur $ServerIP..." -ForegroundColor Cyan

    try {

        $Result = Invoke-Command `
            -ComputerName $ServerIP `
            -Credential (
                New-Object PSCredential (
                    "Administrator",
                    (ConvertTo-SecureString "Infra@2024" -AsPlainText -Force)
                )
            ) `
            -ErrorAction Stop `
            -ScriptBlock {

                $Checks = [ordered]@{}

                # --------------------------------------
                # AD DS
                # --------------------------------------

                $NTDS = Get-Service NTDS -ErrorAction SilentlyContinue

                $Checks.ADDS =
                    ($NTDS -and $NTDS.Status -eq 'Running')

                # --------------------------------------
                # DNS
                # --------------------------------------

                $DNS = Get-Service DNS -ErrorAction SilentlyContinue

                $Checks.DNS =
                    ($DNS -and $DNS.Status -eq 'Running')

                # --------------------------------------
                # Hyper-V
                # --------------------------------------

                $HyperV = Get-WindowsFeature Hyper-V `
                    -ErrorAction SilentlyContinue

                $Checks.HyperV =
                    ($HyperV.InstallState -eq 'Installed')

                # --------------------------------------
                # NAT
                # --------------------------------------

                $Nat = Get-NetNat `
                    -ErrorAction SilentlyContinue

                $Checks.NAT =
                    ($Nat.Count -gt 0)

                # --------------------------------------
                # Domaine
                # --------------------------------------

                try {

                    $Domain = Get-ADDomain `
                        -ErrorAction Stop

                    $Checks.Domain = $true
                }
                catch {

                    $Checks.Domain = $false
                }

                return $Checks
            }

        $WinRM = ":heavy_check_mark:"

        $ADDS =
            if ($Result.ADDS) {
                ":heavy_check_mark:"
            }
            else {
                ":x:"
            }

        $DNS =
            if ($Result.DNS) {
                ":heavy_check_mark:"
            }
            else {
                ":x:"
            }

        $NAT =
            if ($Result.NAT) {
                ":heavy_check_mark:"
            }
            else {
                ":x:"
            }

        $HyperV =
            if ($Result.HyperV) {
                ":heavy_check_mark:"
            }
            else {
                ":x:"
            }

        $Domain =
            if ($Result.Domain) {
                ":heavy_check_mark:"
            }
            else {
                ":x:"
            }

        $PassCount = @(
            $Result.ADDS,
            $Result.DNS,
            $Result.NAT,
            $Result.HyperV,
            $Result.Domain
        ) | Where-Object { $_ }

        if ($PassCount.Count -eq 5) {

            $Status = ":tada:"
            $SuccessCount++
        }
        else {

            $Status = ":x:"
        }

        $md += "| $Counter | [$StudentID](../$StudentID/README.md) | $ServerIP | $WinRM | $ADDS | $DNS | $NAT | $HyperV | $Domain | $Status |"
    }
    catch {

        Write-Host "Impossible de rejoindre $ServerIP" -ForegroundColor Red

        $md += "| $Counter | [$StudentID](../$StudentID/README.md) | $ServerIP | :no_entry: | :no_entry: | :no_entry: | :no_entry: | :no_entry: | :no_entry: | :no_entry: |"
    }

    $Counter++
}

# --------------------------------------
# Résumé
# --------------------------------------

$TotalStudents = $Counter - 1

$Percentage =
    if ($TotalStudents -gt 0) {
        [math]::Round(
            ($SuccessCount * 100.0) / $TotalStudents,
            2
        )
    }
    else {
        0
    }

$md += ""
$md += "| :abacus: | $SuccessCount / $TotalStudents ($Percentage%) | | | | | | | |"

# --------------------------------------
# Export
# --------------------------------------

$OutputFile = ".scripts/Check.md"

$md | Set-Content `
    -Path $OutputFile `
    -Encoding UTF8

Write-Host ""
Write-Host "Check.md généré avec succès !" -ForegroundColor Green
Write-Host "$SuccessCount / $TotalStudents étudiants sont conformes." -ForegroundColor Green