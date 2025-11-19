================================

CONFIG

================================

$MSIPath = “\Software\TeamViewer\TeamViewer_Host.msi”
$CustomConfigID = “XXXXX”
$APIToken = “XXXXXXXXXXX”
$AssignmentOptions = “–grant-easy-access --group XX”

================================

CHECK TEAMVIEWER INSTALL + ASSIGNMENT

================================

$tvRegPath = “HKLM:\SOFTWARE\WOW6432Node\TeamViewer”
$needReinstall = $true  # zawsze wymuszamy reinstalację

if (Test-Path $tvRegPath) {
$tvReg = Get-ItemProperty -Path $tvRegPath -ErrorAction SilentlyContinue

$isAssigned = ($tvReg.AssignmentStatus -eq 1)
$correctConfig = ($tvReg.CustomConfigID -eq $CustomConfigID)

if ($isAssigned -and $correctConfig) {
    Write-Output "TeamViewer jest już poprawnie przypisany – ale wymusimy reinstalację dla pewności."
} else {
    Write-Output "TeamViewer jest zainstalowany, ale brak poprawnego przypisania – reinstalacja wymagana."
}

}

================================

STOP OLD PROCESSES

================================

Write-Output “Zatrzymywanie procesów TeamViewer…”
Get-Process TeamViewer* -ErrorAction SilentlyContinue | ForEach-Object {
Stop-Process $_ -Force -ErrorAction SilentlyContinue
}
Start-Sleep -Seconds 2

================================

REMOVE OLD INSTALLATION

================================

Write-Output “Usuwanie starej instalacji TeamViewer…”

Odinstaluj MSI / EXE

$old = Get-WmiObject -Class Win32_Product | Where-Object {
$.Name -like “TeamViewer*” -or $.Name -like “TeamViewer Host*”
}

foreach ($app in $old) {
Write-Output " - Usuwanie: $($app.Name)"
try {
$app.Uninstall() | Out-Null
} catch {
Write-Output “Błąd podczas odinstalowywania: $($app.Name)”
}
}

Usuń pozostałości w rejestrze

$regPaths = @(
“HKLM:\SOFTWARE\WOW6432Node\TeamViewer”,
“HKLM:\SOFTWARE\TeamViewer”
)

foreach ($path in $regPaths) {
if (Test-Path $path) {
Write-Output “Usuwanie rejestru: $path”
Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
}
}

Usuń pozostałości w folderach

$folders = @(
"C:\Program Files (x86)\TeamViewer",
"C:\ProgramData\TeamViewer"
)

foreach ($f in $folders) {
if (Test-Path $f) {
Write-Output “Usuwanie folderu: $f”
Remove-Item -Path $f -Recurse -Force -ErrorAction SilentlyContinue
}
}

================================

INSTALL TEAMVIEWER HOST

================================

Write-Output “⬇ Instalacja i przypisanie TeamViewer Host…”

$InstallArgs = “/i "$MSIPath” /qn /norestart CUSTOMCONFIGID=$CustomConfigID APITOKEN="$APIToken" ASSIGNMENTOPTIONS="$AssignmentOptions""

Start-Process msiexec.exe -ArgumentList $InstallArgs -Wait

Write-Output “Instalacja zakończona. TeamViewer powinien być przypisany do konsoli.”
exit 0
