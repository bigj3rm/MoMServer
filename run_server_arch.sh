#!/usr/bin/env bash
# run_server_arch.sh
#
# Starts the Minions of Mirth private server on Arch Linux.
#
# Prerequisites (install once before running this script):
#   sudo pacman -S python2 python2-pip
#   pip2 install -r requirements.txt
#
# Optional – if you have a Windows MoM installation (or a copy extracted via
# Wine) set MOM_INSTALL to its path and run Install.py first:
#   export MOM_INSTALL=/path/to/MinionsOfMirthUW
#   python2 Install.py -mom-install-dir="$MOM_INSTALL"
#
# Usage:
#   ./run_server_arch.sh [gameconfig=mom.cfg]
#
# Each server component is launched in its own terminal window.  The script
# tries gnome-terminal, konsole, and xterm in that order.  If none is found
# the components are started as background processes in the current shell and
# their output is written to ./logs/*.log.

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
GAMECONFIG="${1:-gameconfig=mom.cfg}"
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

# Verify key Python packages are available
if ! "$PYTHON2" -c "import twisted" 2>/dev/null; then
    echo "ERROR: Twisted is not installed for python2."
    echo "Run:  pip2 install -r requirements.txt"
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
# Terminal helper – open a new window running a command, falling back to a
# background process with logged output.
# ---------------------------------------------------------------------------
mkdir -p "$SCRIPT_DIR/logs"

open_terminal() {
    local title="$1"
    local cmd="$2"
    local logfile="$SCRIPT_DIR/logs/${title}.log"

    if command -v gnome-terminal &>/dev/null; then
        gnome-terminal --title="$title" -- bash -c "$cmd; read -p 'Press Enter to close...'" &
    elif command -v konsole &>/dev/null; then
        konsole --title "$title" -e bash -c "$cmd; read -p 'Press Enter to close...'" &
    elif command -v xterm &>/dev/null; then
        xterm -title "$title" -e bash -c "$cmd; read -p 'Press Enter to close...'" &
    else
        echo "[$title] No graphical terminal found – logging to $logfile"
        bash -c "$cmd" >"$logfile" 2>&1 &
        echo "[$title] PID $!"
    fi
}

# ---------------------------------------------------------------------------
# Launch server components
# ---------------------------------------------------------------------------
cd "$SCRIPT_DIR"

echo "Starting MasterServer..."
open_terminal "MasterServer" \
    "cd '$SCRIPT_DIR' && '$PYTHON2' MasterServer.py $GAMECONFIG"

echo "Starting GMServer..."
open_terminal "GMServer" \
    "cd '$SCRIPT_DIR' && '$PYTHON2' GMServer.py $GAMECONFIG"

echo "Starting CharacterServer..."
open_terminal "CharacterServer" \
    "cd '$SCRIPT_DIR' && '$PYTHON2' CharacterServer.py $GAMECONFIG"

echo "Starting WorldManager..."
open_terminal "WorldManager" \
    "cd '$SCRIPT_DIR' && '$PYTHON2' WorldManager.py $GAMECONFIG"

echo ""
echo "All server components started."
echo "Use the WorldManager window to create worlds and manage the server."
echo "To register a new account, start the MoM client and click 'Register'."
echo ""
echo "NOTE: The game client (Client.pyw) requires pytge (Torque Game Engine"
echo "Python bindings) which must be compiled from source on Linux."
echo "See the README for details."
