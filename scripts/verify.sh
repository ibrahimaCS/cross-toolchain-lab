#!/usr/bin/env bash
#
#verify.sh - Verifies that the produced binaries have the expected architecture
#
# For each binary in the build/ directory, display:
#   - the output of "file"      (human-readable)
#   - the architecture extracted via readelf
#   - the verdict (OK or MISMATCH)

# Enforce strict script execution:
# -e: Exit immediately if a command exits with a non-zero status.
# -u: Treat unset variables as an error and exit immediately.
# -o pipefail: Catch pipeline errors (return the exit code of the first failing command).
set -euo pipefail

BUILD_DIR="build"
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

# Checks that the path exists AND is a directory.
if [[ ! -d "$BUILD_DIR" ]]; then
    echo -e "${RED}Error:${NC} the directory $BUILD_DIR does not exist. Run 'make all' first"
    exit 1
fi

# declare -A creates an associative array (like a dictionary, keys = strings).
declare -A EXPECTED_ARCH=( 
    [x86]="Advanced Micro Devices X86-64"
    [arm]="ARM"
    [arm64]="AA"
)

ALL_OK=1

# The trailing slash "/*/" ensures we only match directories, not files.
for archdir in "$BUILD_DIR"/*/; do
    # "basename" strips the directory path and trailing slashes, leaving only the folder name (e.g., "x86").
    arch=$(basename "$archdir")

    # ${VAR:-default}: fallback mechanism. Returns empty if the key doesn't exist 
    # to avoid crashing due to 'set -u'.
    expected="${EXPECTED_ARCH[$arch]:-}"

    if [[ -z "$expected" ]]; then
        echo -e "${RED}Unknown Architecture:${NC} $arch"
        continue
    fi

    echo -e "\n${CYAN}--- Architecture: $arch ---- ${NC}"

    for bin in "$archdir"*; do
        #checks if it's a regular file. If false (||), skip to the next iteration.
        [[ -f "$bin" ]] || continue

        echo -e "\n-> ${bin}"

        #Analyze via 'file' in brief mode
        # We pipe "|" the output to "cut". -d', sets the delimiter to a comma, and "-f 1-2" extracts the 1st and 2nd fields.
        echo -n " file : "
        file -b "$bin" | cut -d ',' -f1-2

        # 1. readelf -h: Reads the ELF header of the compiled binary.
        # 2. grep -i 'machine': Filters the output, keeping only the line containing "machine" (case-insensitive).
        # 3. awk -F':' '{print $2}': Splits that line using the colon ':' as a delimiter and prints the 2nd part.
        # 4. xargs: A clever hack used here to strip leading and trailing whitespace from the awk output.
        machine=$(readelf -h "$bin" | grep -i 'machine' | awk -F':' '{print $2}' | xargs)
        echo -n " readelf : $machine "

        #Checking if the $expected string is a SUBSTRING of $machine
        if [[ "$machine" == *"$expected"* ]]; then
            echo -e "${GREEN}[OK]${NC}"
        else
            echo -e "${RED}[MISMATCH - expected : $expected]${NC}"
            #If a mismatch is found, set our boolean flag to false.
            ALL_OK=0
        fi
    done
done


# FINAL VERDICT
echo # Prints an empty newline for clean formatting.

if [[ "$ALL_OK" -eq 1 ]]; then
    echo -e "${GREEN} ✓ All binaries have the right architecture.${NC}"
    exit 0 # A standard success exit code.
else
    echo -e "${RED} ✗ There is  problem with one binary.${NC}"
    exit 1
fi

