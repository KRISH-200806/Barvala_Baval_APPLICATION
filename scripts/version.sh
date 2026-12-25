#!/bin/bash

# ============================================================================
# version.sh - Flutter Version & Release Build Script (FVM Compatible)
# ============================================================================
# Usage: ./scripts/version.sh <versionName> <versionCode>
# Example: ./scripts/version.sh 1.0.69 69
# ============================================================================

set -e  # Exit immediately on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# Helper Functions
# ============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# ============================================================================
# Detect Flutter Command (FVM or Global)
# ============================================================================

FLUTTER_CMD="flutter"

# Check if FVM is available and .fvmrc or .fvm exists in project
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

if command -v fvm &> /dev/null; then
    if [ -f "$PROJECT_ROOT/.fvmrc" ] || [ -d "$PROJECT_ROOT/.fvm" ]; then
        FLUTTER_CMD="fvm flutter"
        log_info "Using FVM Flutter"
    fi
fi

log_info "Flutter command: $FLUTTER_CMD"

# ============================================================================
# Validate Arguments
# ============================================================================

if [ -z "$1" ] || [ -z "$2" ]; then
    log_error "Missing required arguments!"
    echo ""
    echo "Usage: ./scripts/version.sh <versionName> <versionCode>"
    echo ""
    echo "Arguments:"
    echo "  versionName  - The version name (e.g., 1.0.69)"
    echo "  versionCode  - The version code (e.g., 69)"
    echo ""
    echo "Example:"
    echo "  ./scripts/version.sh 1.0.69 69"
    echo ""
    exit 1
fi

VERSION_NAME="$1"
VERSION_CODE="$2"

# Validate versionCode is a number
if ! [[ "$VERSION_CODE" =~ ^[0-9]+$ ]]; then
    log_error "versionCode must be a positive integer!"
    exit 1
fi

# Validate versionName format (basic check)
if ! [[ "$VERSION_NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    log_warning "versionName '$VERSION_NAME' doesn't follow semantic versioning (x.y.z)"
    log_info "Proceeding anyway..."
fi

# ============================================================================
# Define Paths
# ============================================================================

PUBSPEC_FILE="$PROJECT_ROOT/pubspec.yaml"
BUILD_GRADLE_FILE="$PROJECT_ROOT/android/app/build.gradle"
LOCAL_PROPERTIES_FILE="$PROJECT_ROOT/android/local.properties"
STORE_PASSWORD_FILE="$PROJECT_ROOT/documents/storepassword.txt"
if [ ! -f "$STORE_PASSWORD_FILE" ]; then
    STORE_PASSWORD_FILE="$PROJECT_ROOT/android/storepassword.txt"
fi
AAB_OUTPUT="$PROJECT_ROOT/build/app/outputs/bundle/release/app-release.aab"

# ============================================================================
# Verify Required Files Exist
# ============================================================================

log_info "Verifying required files..."

if [ ! -f "$PUBSPEC_FILE" ]; then
    log_error "pubspec.yaml not found at: $PUBSPEC_FILE"
    exit 1
fi

if [ ! -f "$BUILD_GRADLE_FILE" ]; then
    log_error "build.gradle not found at: $BUILD_GRADLE_FILE"
    exit 1
fi

if [ ! -f "$STORE_PASSWORD_FILE" ]; then
    log_error "storepassword.txt not found at: $STORE_PASSWORD_FILE"
    echo ""
    echo "Please create documents/storepassword.txt"
    echo ""
    exit 1
fi

log_success "All required files found!"

# ============================================================================
# Update pubspec.yaml
# ============================================================================

log_info "Updating pubspec.yaml..."

# Use sed to update version line (compatible with both macOS and Linux)
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    sed -i '' "s/^version: .*/version: ${VERSION_NAME}+${VERSION_CODE}/" "$PUBSPEC_FILE"
else
    # Linux
    sed -i "s/^version: .*/version: ${VERSION_NAME}+${VERSION_CODE}/" "$PUBSPEC_FILE"
fi

log_success "pubspec.yaml updated to version: ${VERSION_NAME}+${VERSION_CODE}"

# ============================================================================
# Update android/local.properties
# ============================================================================

log_info "Updating android/local.properties..."

# Check if flutter.versionName exists
if grep -q "flutter.versionName" "$LOCAL_PROPERTIES_FILE" 2>/dev/null; then
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s/^flutter\.versionName=.*/flutter.versionName=${VERSION_NAME}/" "$LOCAL_PROPERTIES_FILE"
        sed -i '' "s/^flutter\.versionCode=.*/flutter.versionCode=${VERSION_CODE}/" "$LOCAL_PROPERTIES_FILE"
    else
        sed -i "s/^flutter\.versionName=.*/flutter.versionName=${VERSION_NAME}/" "$LOCAL_PROPERTIES_FILE"
        sed -i "s/^flutter\.versionCode=.*/flutter.versionCode=${VERSION_CODE}/" "$LOCAL_PROPERTIES_FILE"
    fi
else
    # Append if not exists
    echo "" >> "$LOCAL_PROPERTIES_FILE"
    echo "flutter.versionName=${VERSION_NAME}" >> "$LOCAL_PROPERTIES_FILE"
    echo "flutter.versionCode=${VERSION_CODE}" >> "$LOCAL_PROPERTIES_FILE"
fi

log_success "android/local.properties updated!"

# ============================================================================
# Read Signing Configuration
# ============================================================================

log_info "Reading signing configuration from storepassword.txt..."

# Read values from storepassword.txt (supports both ':' and '=' key-value separators)
STORE_PASSWORD=""
KEY_PASSWORD=""
KEY_ALIAS=""
STORE_FILE=""

while IFS= read -r line || [ -n "$line" ]; do
    # Skip empty lines or comments
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ -z "${line// }" ]] && continue

    if [[ "$line" == *":"* ]]; then
        key="${line%%:*}"
        value="${line#*:}"
    elif [[ "$line" == *"="* ]]; then
        key="${line%%=*}"
        value="${line#*=}"
    else
        continue
    fi

    # Trim whitespace
    key=$(echo "$key" | xargs)
    value=$(echo "$value" | xargs)

    case "$key" in
        storePassword|key_store_password) STORE_PASSWORD="$value" ;;
        keyPassword) KEY_PASSWORD="$value" ;;
        keyAlias|alias) KEY_ALIAS="$value" ;;
        storeFile|key_store_name) STORE_FILE="$value" ;;
    esac
done < "$STORE_PASSWORD_FILE"

if [ -z "$KEY_PASSWORD" ]; then
    KEY_PASSWORD="$STORE_PASSWORD"
fi

# Validate signing config
if [ -z "$STORE_PASSWORD" ] || [ -z "$KEY_ALIAS" ] || [ -z "$STORE_FILE" ]; then
    log_error "Missing signing configuration in storepassword.txt!"
    exit 1
fi

# Verify keystore file exists (check documents/ first)
if [ -f "$PROJECT_ROOT/documents/$STORE_FILE" ]; then
    KEYSTORE_PATH="$PROJECT_ROOT/documents/$STORE_FILE"
elif [ -f "$PROJECT_ROOT/android/$STORE_FILE" ]; then
    KEYSTORE_PATH="$PROJECT_ROOT/android/$STORE_FILE"
elif [ -f "$PROJECT_ROOT/$STORE_FILE" ]; then
    KEYSTORE_PATH="$PROJECT_ROOT/$STORE_FILE"
else
    KEYSTORE_PATH="$PROJECT_ROOT/documents/$STORE_FILE"
fi

if [ ! -f "$KEYSTORE_PATH" ]; then
    log_error "Keystore file not found at: $KEYSTORE_PATH"
    exit 1
fi

log_success "Signing configuration loaded successfully!"

# ============================================================================
# Run Flutter Clean
# ============================================================================

log_info "Running flutter clean..."
cd "$PROJECT_ROOT"
$FLUTTER_CMD clean

log_success "Flutter clean completed!"

# ============================================================================
# Get Flutter Dependencies
# ============================================================================

log_info "Getting Flutter dependencies..."
$FLUTTER_CMD pub get

log_success "Dependencies fetched!"

# ============================================================================
# Build Release AAB
# ============================================================================

log_info "Building release AAB..."
log_info "This may take a few minutes..."

$FLUTTER_CMD build appbundle --release

# ============================================================================
# Verify Output
# ============================================================================

if [ -f "$AAB_OUTPUT" ]; then
    log_success "============================================"
    log_success "BUILD SUCCESSFUL!"
    log_success "============================================"
    echo ""
    log_info "Version: ${VERSION_NAME}+${VERSION_CODE}"
    log_info "AAB Path: $AAB_OUTPUT"
    echo ""
    
    # Get file size
    if [[ "$OSTYPE" == "darwin"* ]]; then
        FILE_SIZE=$(stat -f%z "$AAB_OUTPUT" | awk '{ printf "%.2f MB", $1/1024/1024 }')
    else
        FILE_SIZE=$(stat --printf="%s" "$AAB_OUTPUT" | awk '{ printf "%.2f MB", $1/1024/1024 }')
    fi
    log_info "File Size: $FILE_SIZE"
    echo ""
else
    log_error "Build failed! AAB file not found at: $AAB_OUTPUT"
    exit 1
fi

log_success "Done!"
