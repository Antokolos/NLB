# Загрузка Eclipse Temurin и Maven 3.9.9 в каталог -Tools (Windows).
# Архивы проверяются по закреплённым контрольным суммам.
param([Parameter(Mandatory = $true)][string]$Tools, [switch]$JdkOnly)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # без полосы прогресса Invoke-WebRequest быстрее в разы
# Windows PowerShell 5.1 по умолчанию может не включать TLS 1.2
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem

$MavenVersion = '3.9.9'
$MavenSha512 = '8beac8d11ef208f1e2a8df0682b9448a9a363d2ad13ca74af43705549e72e74c9378823bf689287801cbbfc2f6ea9596201d19ccacfdfb682ee8a2ff4c4418ba'
$MavenUrl = "https://archive.apache.org/dist/maven/maven-3/$MavenVersion/binaries/apache-maven-$MavenVersion-bin.zip"
# На Windows для ARM этот JDK x64 работает через эмуляцию.
$JdkVersion = (Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'temurin-version.txt')).Trim()
$JdkBuild = $JdkVersion.Replace('+', '_')
$JdkTag = 'jdk-' + [Uri]::EscapeDataString($JdkVersion)
$JdkFile = "OpenJDK21U-jdk_x64_windows_hotspot_$JdkBuild.zip"
$JdkUrl = "https://github.com/adoptium/temurin21-binaries/releases/download/$JdkTag/$JdkFile"
$JdkSha256 = 'bbebea1469996b276683c9299c227b294f85c847039c82633218186a4ad4fbf2'

function Get-File([string]$Url, [string]$Target) {
    for ($i = 1; ; $i++) {
        try {
            Invoke-WebRequest -Uri $Url -OutFile $Target -UseBasicParsing
            return
        } catch {
            if ($i -ge 3) { throw "Не удалось скачать ${Url}: $($_.Exception.Message)" }
            Start-Sleep -Seconds (5 * $i)
        }
    }
}

function Test-Sum([string]$File, [string]$Expected, [string]$Algorithm) {
    $actual = (Get-FileHash -Path $File -Algorithm $Algorithm).Hash.ToLowerInvariant()
    if ($actual -ne $Expected.Trim().ToLowerInvariant()) {
        Remove-Item -Force $File
        throw "Контрольная сумма $File не совпала ($Algorithm`: ожидалась $Expected, получена $actual)"
    }
}

# zip -> каталог: содержимое единственной папки архива
function Expand-Single([string]$Zip, [string]$Target) {
    $tmp = "$Target.part"
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    [System.IO.Compression.ZipFile]::ExtractToDirectory($Zip, $tmp)
    $top = Get-ChildItem -Path $tmp -Directory | Select-Object -First 1
    if (Test-Path $Target) { Remove-Item -Recurse -Force $Target }
    Move-Item -Path $top.FullName -Destination $Target
    Remove-Item -Recurse -Force $tmp
}

try {
    New-Item -ItemType Directory -Force -Path $Tools | Out-Null
    $jdk = Join-Path $Tools "temurin-$JdkBuild"
    if (-not (Test-Path (Join-Path $jdk 'bin\java.exe'))) {
        Write-Host "Скачиваю Eclipse Temurin $JdkVersion (Windows x64)..."
        $zip = Join-Path $Tools $JdkFile
        Get-File $JdkUrl $zip
        Test-Sum $zip $JdkSha256 'SHA256'
        Expand-Single $zip $jdk
        Remove-Item -Force $zip
    }
    if ($JdkOnly) {
        Write-Output $jdk
        return
    }
    $maven = Join-Path $Tools 'maven'
    if (-not (Test-Path (Join-Path $maven 'bin\mvn.cmd'))) {
        Write-Host "Скачиваю Maven $MavenVersion..."
        $zip = Join-Path $Tools 'maven.zip'
        Get-File $MavenUrl $zip
        Test-Sum $zip $MavenSha512 'SHA512'
        Expand-Single $zip $maven
        Remove-Item -Force $zip
    }
} catch {
    [Console]::Error.WriteLine("bootstrap: $($_.Exception.Message)")
    exit 1
}
