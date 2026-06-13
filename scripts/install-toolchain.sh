#!/usr/bin/env bash
#
# install-toolchain.sh - Installs the required packages for the project
#
# Usage: bash scripts/install-toolchain.sh
# Or (after chmod +x): ./scripts/install-toolchain.sh
#
# Idempotent : can be safely run multiple times.

# Enforce strict script execution:
# -e: Exit immediately if a command exits with a non-zero status.
# -u: Treat unset variables as an error and exit immediately.
# -o pipefail: Catch pipeline errors (return the exit code of the first failing command).
set -euo pipefail

#--- Constants ----
RED='\033[0;32m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'  # No Color (reset)

PACKAGES=(
    build-essential
    gcc-arm-linux-gnueabihf
    gcc-aarch64-linux-gnu
    qemu-user
    qemu-user-static
    file
    binutils
)

#--- Utility functions ------
log_info(){
    # The $* variable is a built-in Bash feature. 
    # It takes all the parameters passed to the function and combines them into one single string.
    echo -e "${GREEN}[INFO]${NC} $*"
}

log_warn(){
    echo -e "${YELLOW}[WARN]${NC} $*"
}

log_error(){
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

# ----- Pre-checks ---
# EUID := Effective User ID (0 = root)
if [["$EUID" -eq 0]]; then
    log_warn "You are running this script as root. Not necessary - sudo is called explicitly below."
fi

if ! command -v apt >/dev/null 2>&1; then
    log_error "apt not found. This script is intended for Debian/Ubuntu."
    exit 1
fi

# ----- Installation --------
log_info "Updating package list..."
sudo apt update

# ${PACKAGES[*]} outputs all array elements concatenated together.
log_info "Installing packages: ${PACKAGES[*]}"
# "${PACKAGES[@]}" with quotes is crucial: it passes each element as a separate argument.
sudo apt install -y "${PACKAGES[@]}"

# ----- Post-install validation -----
log_info "Validating compilers..."

for cc in gcc gcc arm-linux-gnueabihf-gcc aarch64-linux-gnu-gcc; do
    if command -v "$cc" >/dev/null; then
        version=$("$cc" --version | head -n 1)
        log_info "✓ $cc : $version"
    else
        log_error "✗ $cc not found"
        exit 1
    fi
done

log_info "Installation completed successfully."

