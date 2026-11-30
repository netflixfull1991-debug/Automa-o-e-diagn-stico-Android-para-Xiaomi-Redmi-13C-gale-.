param(
    [string]$ReportPath = ""
)

$ErrorActionPreference = "Continue"
$lines = New-Object System.Collections.Generic.List[string]

function Add-Report([string]$Line) {
    $lines.Add($Line)
    Write-Host $Line
}
function Write-Warn([string]$Message) {
    Write-Host "[AVISO] $Message" -ForegroundColor Yellow
}
function Write-Fail([string]$Message) {
    Write-Host "[ERRO] $Message" -ForegroundColor Red
}

Add-Report "=== Diagnostico Redmi 13C / ADB-Fastboot ==="
Add-Report ("Data: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz"))
Add-Report ("Windows: " + [Environment]::OSVersion.VersionString)

$adb = Get-Command adb -ErrorAction SilentlyContinue
$fastboot = Get-Command fastboot -ErrorAction SilentlyContinue

if (-not $adb) {
    Write-Fail "adb nao encontrado no PATH. Instale Android SDK Platform-Tools."
} else {
    Add-Report ("ADB: " + $adb.Source)
    (& adb version 2>&1) | ForEach-Object { Add-Report "$_" }
    Add-Report "--- adb devices -l ---"
    (& adb devices -l 2>&1) | ForEach-Object { Add-Report "$_" }
    if ($LASTEXITCODE -ne 0) { Write-Warn "ADB retornou codigo $LASTEXITCODE." }
}

if (-not $fastboot) {
    Write-Fail "fastboot nao encontrado no PATH. Instale Android SDK Platform-Tools."
} else {
    Add-Report ("Fastboot: " + $fastboot.Source)
    (& fastboot --version 2>&1) | ForEach-Object { Add-Report "$_" }
    Add-Report "--- fastboot devices ---"
    $fbOutput = @(& fastboot devices 2>&1)
    $fbOutput | ForEach-Object { Add-Report "$_" }

    $detected = $false
    foreach ($line in $fbOutput) {
        if ("$line".Trim() -match '^\S+\s+fastboot$') { $detected = $true; break }
    }

    if ($detected) {
        Add-Report "--- fastboot getvar product (somente leitura) ---"
        (& fastboot getvar product 2>&1) | ForEach-Object { Add-Report "$_" }
        Add-Report "--- fastboot getvar unlocked (somente leitura) ---"
        (& fastboot getvar unlocked 2>&1) | ForEach-Object { Add-Report "$_" }
    } else {
        Write-Warn "Nenhum dispositivo Fastboot detectado. Verifique modo, cabo e driver."
    }
}

Add-Report "=== Fim: nenhum comando de gravacao foi executado. ==="

if ($ReportPath) {
    try {
        $lines | Set-Content -Path $ReportPath -Encoding UTF8
        Write-Host "[INFO] Relatorio salvo em: $ReportPath" -ForegroundColor Cyan
        Write-Warn "Revise e remova serial/identificadores antes de compartilhar."
    } catch {
        Write-Fail "Falha ao salvar relatorio: $($_.Exception.Message)"
    }
}
