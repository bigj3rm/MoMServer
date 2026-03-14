#!/usr/bin/env bash
# run_client_arch.sh
#
# Starts the Minions of Mirth game client on Arch Linux.
#
# Prerequisites (install once before running this script):
#   sudo pacman -S python2 python2-pip
#   pip2 install -r requirements.txt
#
# The client also requires pytge (Torque Game Engine Python bindings).
# pytge is a compiled C extension that must be built from the Torque Engine
# source.  See the README for build instructions.
#
# You also need a copy of the Minions of Mirth game files.  Set MOM_INSTALL to
# point to your MoM installation directory and run Install.py once:
#   export MOM_INSTALL=/path/to/MinionsOfMirthUW
#   python2 Install.py -mom-install-dir="$MOM_INSTALL"
#
# Usage:
#   ./run_client_arch.sh

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# Sanity checks
# ---------------------------------------------------------------------------
if ! command -v python2 &>/dev/null; then
    echo "ERROR: python2 not found."
    echo "Install it with:  sudo pacman -S python2 python2-pip"
    exit 1
fi

PYTHON2="$(command -v python2)"

# Verify Twisted is installed (used by the server components that the client
# talks to locally, and required by mud_ext packages).
if ! "$PYTHON2" -c "import twisted" 2>/dev/null; then
    echo "ERROR: Twisted is not installed for python2."
    echo "Run:  pip2 install -r requirements.txt"
    exit 1
fi

# pytge is the Torque Game Engine Python bindings – a compiled C extension.
# The client cannot start without it.
if ! "$PYTHON2" -c "import pytge" 2>/dev/null; then
    echo "ERROR: pytge (Torque Game Engine Python bindings) is not installed."
    echo ""
    echo "pytge is a compiled C extension that must be built from the Torque"
    echo "Engine source.  Steps:"
    echo ""
    echo "  1. Obtain the Torque Game Engine source (TorqueScript / T2D)."
    echo "  2. Build the Python bindings for your architecture:"
    echo "       cd torque/engine/source"
    echo "       python2 setup.py build_ext --inplace"
    echo "  3. Copy the resulting pytge.so (or pytge*.egg) onto your PYTHONPATH."
    echo ""
    echo "Alternatively, run the Windows MoM client via Wine:"
    echo "  wine 'C:\\Program Files (x86)\\MinionsOfMirthUW\\Mirth.exe'"
    echo ""
    exit 1
fi

# Check that Install.py has been run (common/ directory should exist after
# copying files from the MoM installation).
if [ ! -d "$SCRIPT_DIR/common" ]; then
    echo "ERROR: The 'common' directory is missing."
    echo "You need to run Install.py once to copy files from your MoM"
    echo "installation:"
    echo ""
    echo "  export MOM_INSTALL=/path/to/MinionsOfMirthUW"
    echo "  python2 Install.py -mom-install-dir=\"\$MOM_INSTALL\""
    echo ""
    exit 1
fi

# ---------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------
export MOM_INSTALL="${MOM_INSTALL:-$SCRIPT_DIR}"
export PYTHONPATH="$SCRIPT_DIR:$MOM_INSTALL:$MOM_INSTALL/library.zip:${PYTHONPATH:-}"

# ---------------------------------------------------------------------------
# Launch the client
# ---------------------------------------------------------------------------
cd "$SCRIPT_DIR"

echo "Starting Minions of Mirth client..."
exec "$PYTHON2" Client.pyw
