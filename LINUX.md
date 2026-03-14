# Minions of Mirth on Linux — End-to-End Guide

> **Security warning:** This project uses code and libraries written over a
> decade ago. There are likely unpatched security vulnerabilities. Only run
> the server with people you trust, ideally over a VPN if you need remote
> access.

This guide covers everything needed to run a Minions of Mirth private server
on Linux (Arch Linux commands shown; adapt `pacman` calls for your distro).
Playing the game client on Linux is also documented below.

---

## Overview

| Component | Needs Torque Engine (`pytge`)? | Covered here |
|---|---|---|
| MasterServer | No | ✅ Step 5 |
| GMServer | No | ✅ Step 5 |
| CharacterServer | No | ✅ Step 5 |
| WorldManager | No | ✅ Step 5 |
| Game client (`Client.pyw`) | **Yes** | ✅ Step 6 |

The server components are pure Python 2.7 + Twisted and run on Linux without
the Torque Engine. The game client requires `pytge` (compiled C extension);
running the Windows client via Wine is the easier path.

---

## Step 1 — Install system prerequisites

```bash
sudo pacman -S python2 python2-pip git
```

For the Wine client path (optional, see Step 6):

```bash
sudo pacman -S wine wine-mono
```

---

## Step 2 — Get the Minions of Mirth game files

The server and client both need the original MoM game data. You can obtain it
one of two ways:

**Option A — Copy from a Windows machine**

On the Windows machine where MoM is installed (default path
`C:\Program Files (x86)\MinionsOfMirthUW`), copy the entire directory to your
Linux machine, for example to `~/MinionsOfMirthUW`.

**Option B — Install via Wine**

```bash
# Download the MoM installer, then:
wine MoMInstaller.exe
# The game installs to ~/.wine/drive_c/Program Files (x86)/MinionsOfMirthUW
```

Once you have the game files, set `MOM_INSTALL` to point at them:

```bash
export MOM_INSTALL=~/MinionsOfMirthUW
# or for Wine:
export MOM_INSTALL="$HOME/.wine/drive_c/Program Files (x86)/MinionsOfMirthUW"
```

> **Tip:** Add this `export` line to your `~/.bashrc` so it persists across
> sessions.

---

## Step 3 — Clone this repository

```bash
git clone https://github.com/bigj3rm/MoMServer.git
cd MoMServer
```

> Make sure the path you choose has **no spaces**.

---

## Step 4 — Install Python dependencies and copy game files

```bash
# Install Python packages
pip2 install -r requirements.txt

# Copy required files from the MoM installation into this repo
python2 Install.py -mom-install-dir="$MOM_INSTALL"
```

`Install.py` creates the `common/` directory in the repo. The server scripts
will not start without it.

---

## Step 5 — Start the server

```bash
./run_server_arch.sh
```

This starts four server components — MasterServer, GMServer, CharacterServer,
and WorldManager — each in its own terminal window. It tries `gnome-terminal`,
`konsole`, then `xterm` in that order. If no graphical terminal is found, the
processes run in the background and write logs to `./logs/`.

You can pass a custom game config file as an argument (defaults to `mom.cfg`):

```bash
./run_server_arch.sh gameconfig=mom.cfg
```

### Server ports

Open these ports in your firewall if needed:

| Service | Port(s) |
|---|---|
| MasterServer | 2002 |
| GMServer | 2003 |
| CharacterServer | Unknown (not documented in TMMOKit) |
| WorldServer | 2006, 7001, 7002, 29000–29020 |

> ⚠️ Exposing these ports to the internet is discouraged — see the security
> warning at the top.

### Optional server configuration

To customise the server before starting it, edit:

```
mud_ext/gamesettings.py
mud_ext/server/serversettings.py
projects/mom.cfg
```

After you create a world via the WorldManager, a per-world config is written to:

```
serverconfig/<WorldName>.py
```

---

## Step 6 — Connect with the game client

### Option A — Run the TMMOKit client natively (requires `pytge`)

The `Client.pyw` included in this repo requires `pytge` (Torque Game Engine
Python bindings), which is a compiled C extension. Once `pytge` is on your
`PYTHONPATH`, use the provided script:

```bash
./run_client_arch.sh
```

The script verifies all prerequisites and launches `Client.pyw` with the
correct environment. If `pytge` is not found, it prints detailed build
instructions.

> **Building `pytge` from source** is non-trivial — it requires the full
> Torque Engine source tree. Unless you specifically need this, **Option B**
> below is much easier.

### Option B — Run the Windows client via Wine (recommended)

```bash
wine "$MOM_INSTALL/Mirth.exe"
```

The Wine client connects to `master.minionsofmirth.net` by default.  To
redirect that to your local Linux server, add an entry to your hosts file:

```bash
echo "127.0.0.1 master.minionsofmirth.net" | sudo tee -a /etc/hosts
```

Replace `127.0.0.1` with your server's IP address if the client and server are
on different machines.

> **Note:** The default MoM client will only display servers whose names start
> with `PREMIUM ` or `FREE ` — this is handled automatically by the TMMOKit
> server code.

### Option C — Run the Windows client on a Windows PC

Point your Windows machine at the Linux server by editing
`C:\Windows\System32\drivers\etc\hosts`:

```
# Replace with the IP of your Linux server
192.168.1.100 master.minionsofmirth.net
```

---

## Step 7 — Create an account

1. Start the MoM client (via any option above).
2. Click **Register**.
3. Fill in a username, password, and email address (the email is not used).
4. A window will display the account's password — note it down.

---

## Troubleshooting

| Error | Fix |
|---|---|
| `ERROR: python2 not found` | `sudo pacman -S python2 python2-pip` |
| `ERROR: Twisted is not installed` | `pip2 install -r requirements.txt` |
| `ERROR: The 'common' directory is missing` | Run `python2 Install.py -mom-install-dir="$MOM_INSTALL"` |
| `ERROR: pytge … is not installed` | Use Wine client (Option B) or build `pytge` from Torque Engine source |
| Client shows no servers | Make sure all four server components are running and the `hosts` redirect is in place |

---

## Useful references

- [TMMOKit description](https://realmcrafter.boards.net/thread/99/started-installing-tmmokit-read-first)
- [TMMOKit documentation](https://web.archive.org/web/20111210231923/http://www.mmoworkshop.com/trac/mom/wiki/Documentation)
- [Server architecture v2](https://web.archive.org/web/20111211020107/http://www.mmoworkshop.com/trac/mom/wiki/ServerArchitecture)
