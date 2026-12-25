# ============================================================================
# version.ps1 - Flutter Version & Release Build Script (FVM Compatible)
# ============================================================================
# Usage: .\scripts\version.ps1 -VersionName "1.0.69" -VersionCode 69
# Example: .\scripts\version.ps1 1.0.69 69
# ============================================================================

param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$VersionName,
    
    [Parameter(Mandatory=$true, Position=1)]
    [int]$VersionCode
)

$ErrorActionPreference = "Stop"

# ============================================================================
# Helper Functions
# ============================================================================

function Write-Info($message) {
    Write-Host "[INFO] $message" -ForegroundColor Blue
}

function Write-Success($message) {
    Write-Host "[SUCCESS] $message" -ForegroundColor Green
}

function Write-Warning($message) {
    Write-Host "[WARNING] $message" -ForegroundColor Yellow
}

function Write-Error($message) {
    Write-Host "[ERROR] $message" -ForegroundColor Red
}

# ============================================================================
# Detect Flutter Command (FVM or Global)
# ============================================================================

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptDir

$FlutterCmd = "flutter"

# Check if FVM is available and .fvmrc or .fvm exists in project
$fvmExists = Get-Command fvm -ErrorAction SilentlyContinue
$fvmrcExists = Test-Path "$ProjectRoot\.fvmrc"
$fvmDirExists = Test-Path "$ProjectRoot\.fvm"

if ($fvmExists -and ($fvmrcExists -or $fvmDirExists)) {
    $FlutterCmd = "fvm flutter"
    Write-Info "Using FVM Flutter"
}

Write-Info "Flutter command: $FlutterCmd"

# ============================================================================
# Validate Arguments
# ============================================================================

# Validate versionName format (basic check)
if (-not ($VersionName -match '^\d+\.\d+\.\d+$')) {
    Write-Warning "versionName '$VersionName' doesn't follow semantic versioning (x.y.z)"
    Write-Info "Proceeding anyway..."
}

# ============================================================================
# Define Paths
# ============================================================================

$PubspecFile = "$ProjectRoot\pubspec.yaml"
$BuildGradleFile = "$ProjectRoot\android\app\build.gradle"
$LocalPropertiesFile = "$ProjectRoot\android\local.properties"
$StorePasswordFile = "$ProjectRoot\android\storepassword.txt"
$AabOutput = "$ProjectRoot\build\app\outputs\bundle\release\app-release.aab"

# ============================================================================
# Verify Required Files Exist
# ============================================================================

Write-Info "Verifying required files..."

if (-not (Test-Path $PubspecFile)) {
    Write-Error "pubspec.yaml not found at: $PubspecFile"
    exit 1
}

if (-not (Test-Path $BuildGradleFile)) {
    Write-Error "build.gradle not found at: $BuildGradleFile"
    exit 1
}

if (-not (Test-Path $StorePasswordFile)) {
    Write-Error "storepassword.txt not found at: $StorePasswordFile"
    Write-Host ""
    Write-Host "Please create android\storepassword.txt with the following format:"
    Write-Host "  storePassword=YOUR_STORE_PASSWORD"
    Write-Host "  keyPassword=YOUR_KEY_PASSWORD"
    Write-Host "  keyAlias=upload"
    Write-Host "  storeFile=upload-keystore.jks"
    Write-Host ""
    exit 1
}

Write-Success "All required files found!"

# ============================================================================
# Update pubspec.yaml
# ============================================================================

Write-Info "Updating pubspec.yaml..."

$pubspecContent = Get-Content $PubspecFile -Raw
$pubspecContent = $pubspecContent -replace 'version: .+', "version: $VersionName+$VersionCode"
Set-Content -Path $PubspecFile -Value $pubspecContent -NoNewline

Write-Success "pubspec.yaml updated to version: $VersionName+$VersionCode"

# ============================================================================
# Update android/local.properties
# ============================================================================

Write-Info "Updating android/local.properties..."

if (Test-Path $LocalPropertiesFile) {
    $localPropsContent = Get-Content $LocalPropertiesFile -Raw
    
    if ($localPropsContent -match 'flutter\.versionName=') {
        $localPropsContent = $localPropsContent -replace 'flutter\.versionName=.+', "flutter.versionName=$VersionName"
        $localPropsContent = $localPropsContent -replace 'flutter\.versionCode=.+', "flutter.versionCode=$VersionCode"
    } else {
        $localPropsContent += "`nflutter.versionName=$VersionName`nflutter.versionCode=$VersionCode"
    }
    
    Set-Content -Path $LocalPropertiesFile -Value $localPropsContent -NoNewline
} else {
    # Create new file
    $content = "flutter.versionName=$VersionName`nflutter.versionCode=$VersionCode"
    Set-Content -Path $LocalPropertiesFile -Value $content
}

Write-Success "android/local.properties updated!"

# ============================================================================
# Read Signing Configuration
# ============================================================================

Write-Info "Reading signing configuration from storepassword.txt..."

$storeProps = @{}
Get-Content $StorePasswordFile | ForEach-Object {
    if ($_ -match '(.+)=(.+)') {
        $storeProps[$matches[1].Trim()] = $matches[2].Trim()
    }
}

# Validate signing config
$requiredKeys = @('storePassword', 'keyPassword', 'keyAlias', 'storeFile')
foreach ($key in $requiredKeys) {
    if (-not $storeProps.ContainsKey($key) -or [string]::IsNullOrEmpty($storeProps[$key])) {
        Write-Error "Missing '$key' in storepassword.txt!"
        Write-Host ""
        Write-Host "Required format:"
        Write-Host "  storePassword=YOUR_STORE_PASSWORD"
        Write-Host "  keyPassword=YOUR_KEY_PASSWORD"
        Write-Host "  keyAlias=upload"
        Write-Host "  storeFile=upload-keystore.jks"
        Write-Host ""
        exit 1
    }
}

# Verify keystore file exists
$keystorePath = "$ProjectRoot\android\$($storeProps['storeFile'])"
if (-not (Test-Path $keystorePath)) {
    Write-Error "Keystore file not found at: $keystorePath"
    exit 1
}

Write-Success "Signing configuration loaded successfully!"

# ============================================================================
# Run Flutter Clean
# ============================================================================

Write-Info "Running flutter clean..."
Set-Location $ProjectRoot

if ($FlutterCmd -eq "fvm flutter") {
    & fvm flutter clean
} else {
    & flutter clean
}

Write-Success "Flutter clean completed!"

# ============================================================================
# Get Flutter Dependencies
# ============================================================================

Write-Info "Getting Flutter dependencies..."

if ($FlutterCmd -eq "fvm flutter") {
    & fvm flutter pub get
} else {
    & flutter pub get
}

Write-Success "Dependencies fetched!"

# ============================================================================
# Build Release AAB
# ============================================================================

Write-Info "Building release AAB..."
Write-Info "This may take a few minutes..."

if ($FlutterCmd -eq "fvm flutter") {
    & fvm flutter build appbundle --release
} else {
    & flutter build appbundle --release
}

# ============================================================================
# Verify Output
# ============================================================================

if (Test-Path $AabOutput) {
    Write-Host ""
    Write-Success "============================================"
    Write-Success "BUILD SUCCESSFUL!"
    Write-Success "============================================"
    Write-Host ""
    Write-Info "Version: $VersionName+$VersionCode"
    Write-Info "AAB Path: $AabOutput"
    Write-Host ""
    
    # Get file size
    $fileSize = (Get-Item $AabOutput).Length / 1MB
    Write-Info ("File Size: {0:N2} MB" -f $fileSize)
    Write-Host ""
} else {
    Write-Error "Build failed! AAB file not found at: $AabOutput"
    exit 1
}

Write-Success "Done!"
