#!/usr/bin/env bash

# clean.sh — Deletes all build artifacts.
# This script safely removes the build/ directory but asks for confirmation first.

set -euo pipefail

# dirname "${BASH_SOURCE[0]}" -> Gets the relative path to the folder containing this script
# pwd -> Prints the absolute path of that folder
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#"dirname" on a folder path strips the last component, moving us up to the parent directory since the project root is one level up.
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

# Check if the "build" directory exists before trying to delete it.
if [[ -d build ]]; then

    # Prompt the user for confirmation.
    # -r : Raw input (prevents backslashes from acting as escape characters).
    # -p : Displays the prompt string right before taking input.
    # The user's input is saved in the variable "answer".
    read -rp "Delete build/ directory? [y/N] " answer

    case "$answer" in
        # Match 'y' or 'Y', OR (|) match 'yes' in any case combination (e.g., Yes, YES, yEs).
        [yY]|[yY][eE][sS])
            rm -rf build/
            echo "✓ build/ deleted." ;;
        
        # For anything else
        *)
            echo "Cancelled."
            exit 0;;
    esac

else
    echo "Nothing to clean"
fi
