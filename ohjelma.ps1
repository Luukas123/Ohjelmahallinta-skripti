param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("chrome","7zip")]
    [string]$Program,

    [switch]$I,   # Install
    [switch]$R    # Remove
)

if (-not ($I -or $R)) {
    Write-Host "Käyttö:"
    Write-Host "  -Program chrome|7zip -I  = Asenna"
    Write-Host "  -Program chrome|7zip -R  = Poista"
    Exit 1
}


switch ($Program) {

    "chrome" {
        $DisplayName = "Google Chrome"
        $Installer = Join-Path $PSScriptRoot "ChromeSetup.exe"
        $InstallArgs = "/silent /install"
    }

    "7zip" {
        $DisplayName = "7-Zip"
        $Installer = Join-Path $PSScriptRoot "7z2600-x64.exe"
        $InstallArgs = "/S"
    }
}


$InstalledApps = Get-ItemProperty `
HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, `
HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* `
-ErrorAction SilentlyContinue |
Select DisplayName, UninstallString, PSChildName, InstallLocation


function Remove-Program {

    Write-Host "Poistetaan $DisplayName..."

    foreach ($app in $InstalledApps) {

        if ($app.DisplayName -and $app.DisplayName -like "*$DisplayName*") {

            Write-Host "Löytyi: $($app.DisplayName)"

            if ($app.UninstallString -match "msiexec") {
                Start-Process "msiexec.exe" `
                    -ArgumentList "/x $($app.PSChildName) /qn" `
                    -Wait
            }
            elseif ($app.UninstallString) {
                Start-Process $app.UninstallString `
                    -ArgumentList "/S" `
                    -Wait
            }

            Write-Host "$DisplayName poistettu."
            return
        }
    }

    Write-Host "$DisplayName ei ole asennettuna."
}


function Install-Program {

    if (-not (Test-Path $Installer)) {
        Write-Host "Asennustiedostoa ei löytynyt: $Installer"
        Exit 1
    }

    Write-Host "Asennetaan $DisplayName..."
    Start-Process $Installer -ArgumentList $InstallArgs -Wait
    Write-Host "$DisplayName asennettu."
}


if ($R) { Remove-Program }
if ($I) { Install-Program }