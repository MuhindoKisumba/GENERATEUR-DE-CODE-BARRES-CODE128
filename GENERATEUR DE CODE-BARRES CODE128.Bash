####################################################################################################
# GENERATEUR DE CODE-BARRES CODE128
# Auteur  : MUHINDO KISUMBA ABDIEL
# Version : 1.0
# Description :
#   - Télécharge automatiquement ZXing.Net si nécessaire
#   - Génère un code-barres Code128
#   - Sauvegarde au format PNG
#
# Compatible :
#   - Windows PowerShell 5.1
#   - PowerShell 7+
####################################################################################################

Clear-Host

#==================================================================================
# PARAMETRES
#==================================================================================

$Texte = Read-Host "Entrez le texte du code-barres"

if([string]::IsNullOrWhiteSpace($Texte))
{
    Write-Host "Aucune valeur saisie." -ForegroundColor Red
    exit
}

$Largeur = 600
$Hauteur = 180

$Dossier = "$PSScriptRoot\Barcode"

if(!(Test-Path $Dossier))
{
    New-Item -ItemType Directory -Path $Dossier | Out-Null
}

$Fichier = Join-Path $Dossier "$Texte.png"

#==================================================================================
# DOSSIER LIB
#==================================================================================

$Lib = "$PSScriptRoot\Lib"

if(!(Test-Path $Lib))
{
    New-Item -ItemType Directory -Path $Lib | Out-Null
}

$Dll = Join-Path $Lib "ZXing.Net.dll"

#==================================================================================
# TELECHARGEMENT DLL SI ABSENTE
#==================================================================================

if(!(Test-Path $Dll))
{
    Write-Host ""
    Write-Host "Téléchargement de ZXing.Net..." -ForegroundColor Yellow

    $Zip = Join-Path $env:TEMP "ZXing.Net.zip"

    $Url = "https://www.nuget.org/api/v2/package/ZXing.Net"

    Invoke-WebRequest `
        -Uri $Url `
        -OutFile $Zip

    $Extract = Join-Path $env:TEMP "ZXing"

    if(Test-Path $Extract)
    {
        Remove-Item $Extract -Recurse -Force
    }

    Expand-Archive `
        -Path $Zip `
        -DestinationPath $Extract

    $SourceDll = Get-ChildItem `
        -Path $Extract `
        -Recurse `
        -Filter "zxing.dll" |
        Select-Object -First 1

    if($SourceDll -eq $null)
    {
        Write-Host "Impossible de trouver la DLL ZXing." -ForegroundColor Red
        exit
    }

    Copy-Item `
        $SourceDll.FullName `
        $Dll `
        -Force

    Remove-Item $Zip -Force
}

#==================================================================================
# CHARGEMENT DLL
#==================================================================================

Add-Type -Path $Dll

Add-Type -AssemblyName System.Drawing

#==================================================================================
# CREATION WRITER
#==================================================================================

$options = New-Object ZXing.Common.EncodingOptions
$options.Width = $Largeur
$options.Height = $Hauteur
$options.Margin = 10
$options.PureBarcode = $false

$writer = New-Object ZXing.BarcodeWriter

$writer.Format = [ZXing.BarcodeFormat]::CODE_128
$writer.Options = $options

#==================================================================================
# GENERATION IMAGE
#==================================================================================

$image = $writer.Write($Texte)

$image.Save(
    $Fichier,
    [System.Drawing.Imaging.ImageFormat]::Png
)

$image.Dispose()

#==================================================================================
# AFFICHAGE
#==================================================================================

Write-Host ""
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host "Code-barres généré avec succès !" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Texte     : $Texte"
Write-Host "Fichier   : $Fichier"
Write-Host ""
Write-Host "Ouverture du fichier..."

Start-Process $Fichier