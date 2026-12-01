# --------------------------------------
# INF1084 - Validation Hyper‑V
# Vérifie :
#   ✅ DC<ID>
#   ✅ CLIENT01
#   ✅ LABNAT
#   ✅ Préfixe NAT
# --------------------------------------

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$PSDefaultParameterValues['Set-Content:Encoding'] = 'utf8'

# --------------------------------------
# Charger les étudiants
# --------------------------------------

. ../.scripts/students.ps1

# --------------------------------------
# VALIDATION
# --------------------------------------

# Importer les fonctions
. ../.scripts/functions.ps1
. ../.scripts/commons.ps1

if (-not $SERVERS) {
    Write-Host "La variable `$SERVERS n'a pas été trouvée." -ForegroundColor Red
    exit
}


# --------------------------------------
# Authentification
# --------------------------------------

$User = "Administrator"

$Password = ConvertTo-SecureString `
    "Infra@2024" `
    -AsPlainText `
    -Force

$Credential = New-Object PSCredential (
    $User,
    $Password
)

# --------------------------------------
# README
# --------------------------------------

$timestamp = Get-Date -Format "dd-MM-yyyy HH:mm"

$md = @()

# Préparer le Markdown
$md = @()
$md += "# Precision au $timestamp"
$md += ""
$md += "| Table des matieres            | Description                                             |"
$md += "|-------------------------------|---------------------------------------------------------|"
$md += "| :a: [Presence](#a-presence)   | L'etudiant.e a fait son travail    :white_check_mark:   |"
$md += "| :b: [Precision](#b-precision) | L'etudiant.e a reussi son travail  :tada:               |"
$md += ""
$md += "## Legende"
$md += ""
$md += "## Verification de l'infrastructure HyperV"
$md += ""
$md += "| Symbole | Signification |"
$md += "|----------|-------------|"
$md += "| :white_check_mark: | Conforme |"
$md += "| :x: | Non conforme |"
$md += "| :no_entry: | Connexion impossible |"
$md += "| :tada: | Tous les criteres valides |"
$md += ""
$md += "| # | Etudiant | Serveur | DC | CLIENT01 | LABNAT | Prefixe NAT | Resultat |"
$md += "|---|----------|---------|----|----------|--------|-------------|----------|"

# --------------------------------------
# Validation
# --------------------------------------

$SuccessCount = 0
$Counter = 1

for ($i = 0; $i -lt $STUDENTS.Count; $i++) {

    $parts = $STUDENTS[$i] -split '\|'

    $ServerIP  = $SERVERS[$i]

    $StudentID = $parts[0]
    $GitHubID  = $parts[1]
    $AvatarID  = $parts[2]


    $url    = Get-GitHubAvatarLink -GitHubID $GitHubID -AvatarID $AvatarID

    Write-Host ""
    Write-Host "Validation $StudentID sur $ServerIP..." -ForegroundColor Cyan

    try {

        $Result = Invoke-Command `
            -ComputerName $ServerIP `
            -Credential $Credential `
            -ErrorAction Stop `
            -ScriptBlock {

                param($StudentID)

                $DCName = "DC$StudentID"

                $DC = Get-VM `
                    -Name $DCName `
                    -ErrorAction SilentlyContinue

                $CLIENT = Get-VM `
                    -Name "CLIENT01" `
                    -ErrorAction SilentlyContinue

                $NAT = Get-NetNat `
                    -Name "LABNAT" `
                    -ErrorAction SilentlyContinue

                [PSCustomObject]@{

                    DC =
                        ($DC -and $DC.State -eq "Running")

                    CLIENT =
                        ($CLIENT -and $CLIENT.State -eq "Running")

                    NAT =
                        ($null -ne $NAT)

                    NATPrefix =
                        if ($NAT) {
                            $NAT.InternalIPInterfaceAddressPrefix
                        }
                        else {
                            ""
                        }

                    NATName =
                        if ($NAT) {
                            $NAT.Name
                        }
                        else {
                            ""
                        }
                }

            } -ArgumentList $StudentID

        # --------------------------------------
        # Icônes
        # --------------------------------------

        $DCIcon =
            if ($Result.DC) {
                ":white_check_mark:"
            }
            else {
                ":x:"
            }

        $ClientIcon =
            if ($Result.CLIENT) {
                ":white_check_mark:"
            }
            else {
                ":x:"
            }

        $NatIcon =
            if ($Result.NAT) {
                ":white_check_mark:"
            }
            else {
                ":x:"
            }

        $NatPrefix =
            if ($Result.NATPrefix) {
                $Result.NATPrefix
            }
            else {
                "N/A"
            }

        # --------------------------------------
        # Résultat final
        # --------------------------------------

        if (
            $Result.DC -and
            $Result.CLIENT -and
            $Result.NAT
        ) {

            $ResultIcon = ":tada:"
            $SuccessCount++
        }
        else {

            $ResultIcon = ":warning:"
        }

        Write-Host "DC        : $DCIcon"
        Write-Host "CLIENT01  : $ClientIcon"
        Write-Host "LABNAT    : $NatIcon"
        Write-Host "Préfixe   : $NatPrefix"

        $md += "| $Counter | [$StudentID](../$StudentID/README.md) $url | $ServerIP | $DCIcon | $ClientIcon | $NatIcon | $NatPrefix | $ResultIcon |"
    }
    catch {

        Write-Host "Connexion impossible à $ServerIP : $($_.Exception.Message)" `
            -ForegroundColor Red

        $md += "| $Counter | $StudentID | $ServerIP | :no_entry: | :no_entry: | :no_entry: | N/A | :no_entry: |"
    }

    $Counter++
}

# --------------------------------------
# Résumé
# --------------------------------------

$TotalStudents = $Counter - 1

if ($TotalStudents -gt 0) {

    $Percentage = [math]::Round(
        ($SuccessCount * 100.0) / $TotalStudents,
        2
    )
}
else {

    $Percentage = 0
}

$md += "| :abacus: | `$\displaystyle\sum_{i=1}^{$TotalStudents} s_i$ = $SuccessCount :chart_with_upwards_trend: = $Percentage% | | | | | | | | |"

# --------------------------------------
# Export
# --------------------------------------

$OutputFile = ".scripts/Check.md"

$md | Set-Content `
    -Path $OutputFile `
    -Encoding UTF8

Write-Host ""
Write-Host "Check.md généré avec succès !" -ForegroundColor Green
Write-Host "$SuccessCount / $TotalStudents étudiants conformes." -ForegroundColor Green
Write-Host "Rapport : $OutputFile" -ForegroundColor Yellow