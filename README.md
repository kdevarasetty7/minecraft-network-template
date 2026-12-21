# Minecraft Network Template

**Launch a full Minecraft network in minutes.** Velocity proxy, login server, lobby and survival, with room for bedwars, events or anything else. Works for cracked Java players, Java 1.8.9 to 26.3, and Eaglercraft (browser players). Looking for testers.

![License: MIT](https://img.shields.io/badge/license-MIT-green) ![Minecraft: 1.8.9 to 26.3](https://img.shields.io/badge/minecraft-1.8.9%20to%2026.3-blue) ![Eaglercraft supported](https://img.shields.io/badge/eaglercraft-supported-orange)

- Works for **any server name**: one command asks for it and fills it in everywhere.
- **One command per new server:** `bash new-server.sh bedwars 25569`
- **Secure by default:** secret generated for you, backends hidden from the internet, login enforced.
- **`doctor.sh` checks your setup** and tells you exactly what is wrong before players find out.
- **Config and scripts only.** No jars, worlds or secrets in the repo.

## Contents

1. [Quick start](#quick-start)
2. [What players can join with](#what-players-can-join-with)
3. [How it works](#how-it-works)
4. [The scripts](#the-scripts)
5. [Cracked players and login security](#cracked-players-and-login-security)
6. [Eaglercraft](#eaglercraft)
7. [Adding servers](#adding-servers)
8. [Security checklist](#security-checklist)
9. [Updating](#updating)
10. [Troubleshooting](#troubleshooting)
11. [FAQ](#faq)

---

## Quick start

You need a Linux machine (or Windows with Git Bash or WSL), **Java 25**, `curl`, `python3` and `tmux`.

```bash
git clone https://github.com/kdevarasetty7/minecraft-network-template
cd minecraft-network-template

bash setup.sh              # asks for your server name, builds the folders, makes the secret
bash download-jars.sh      # downloads Paper and Velocity from the official PaperMC service
```

Then install the plugins from [`plugins.md`](plugins.md) (AuthMe on `login`, EaglerXServer and the Via plugins on `proxy`, LuckPerms on `proxy`), and:

```bash
bash doctor.sh             # checks everything is set up correctly
bash start-all.sh          # starts every server in tmux, proxy last
```

Players join at `your-ip:25565`. That is the only port you open to the internet.

First start only: each server creates an `eula.txt`. Open it and set `eula=true` if you agree to the [Minecraft EULA](https://aka.ms/MinecraftEULA), then start again.

Stop everything with `bash stop-all.sh`. Look at one server with `tmux attach -t mc-lobby` (leave with Ctrl+B then D).

---

## What players can join with

| Client | Supported |
|--------|-----------|
| Java 1.8.9 up to 26.3 | Yes (ViaVersion, ViaBackwards, ViaRewind) |
| Cracked / offline-mode Java accounts | Yes (login protected by AuthMe) |
| Eaglercraft (EaglercraftX 1.8, Eaglercraft 1.12.2) | Yes (EaglerXServer) |
| Eaglercraft 1.5.2 | Yes, with the optional EaglerXRewind add-on |

Always test with a 1.8.9 client, a 26.3 client and an Eaglercraft client before opening.

---

## How it works

```
                  Players (Java 1.8.9-26.3, cracked, Eaglercraft)
                                    |
                              port 25565 (public)
                                    v
                      +---------------------------+
                      |  VELOCITY PROXY           |  <- the ONLY public server
                      |  EaglerXServer, Via*      |
                      +---------------------------+
                        |        |        |       \
              127.0.0.1 |        |        |        \  (add as many as you like)
                        v        v        v         v
                     login    lobby   survival   bedwars / events / ...
                    (AuthMe)  (hub)
```

- **proxy**: Velocity. Everyone connects here and it forwards players to the backends.
- **login**: Paper server where players `/register` and `/login` (AuthMe). New players always land here first.
- **lobby**: Paper hub. After logging in, players are sent here.
- **survival**: Paper survival server (an example game server).

Each backend is its own Paper server with its own RAM, so a busy minigame can't lag the lobby. Backends only listen on `127.0.0.1`, so nobody can skip the login by connecting to them directly.

| Server   | Port  | Public? |
|----------|-------|---------|
| Velocity | 25565 | **Yes** (the only one) |
| login    | 25566 | No |
| lobby    | 25567 | No |
| survival | 25568 | No |
| bedwars, events, ... (added later) | 25569 and up | No |

RAM guide: proxy 1 GB, login 1 GB, lobby 2 GB, survival 4 GB or more, minigames 2 to 3 GB each. Change it in each folder's `start.sh` (`MEM=`).

---

## The scripts

The repo is flat (no folders). The scripts build the folders on your server machine. The folders are git-ignored, so secrets never reach GitHub.

| Script | What it does |
|--------|--------------|
| `setup.sh` | Asks for your server name, creates `proxy`, `login`, `lobby`, `survival`, copies the configs, generates the forwarding secret and fills it in everywhere |
| `download-jars.sh [version]` | Downloads the latest Velocity and Paper (default 26.3) from PaperMC's official download service |
| `doctor.sh` | Checks Java, ports, secrets, bindings, plugins, EULA and tells you what to fix |
| `start-all.sh` / `stop-all.sh` | Start and stop every server in tmux, in the right order |
| `new-server.sh <name> <port> [mem]` | Creates a new backend and registers it in Velocity |
| `start-backend.sh`, `start-proxy.sh` | Copied into each folder as `start.sh`. Uses Aikar's JVM flags and restarts after a crash |

Config files you can edit before running `setup.sh`: `velocity.toml`, `login-server.properties`, `lobby-server.properties`, `survival-server.properties`, `template-server.properties` (used for new servers). Settings for plugins: `authme-recommended.yml`, `luckperms-commands.txt`.

---

## Cracked players and login security

With `online-mode=false`, **anyone can join with any username, including your owner's.** Do all of this:

1. Install **AuthMe Reloaded** on the `login` server only. Merge the settings from `authme-recommended.yml` into `login/plugins/AuthMe/config.yml`. They send players to the lobby after login.
2. Install **LuckPerms (Velocity version)** on the proxy and run the commands in `luckperms-commands.txt`. This blocks Velocity's `/server` command so nobody can skip the login by typing `/server lobby`.
3. **Never give staff proxy permissions by username.** On a cracked network an attacker can join with your admin's name. Keep proxy permissions locked for everyone and let players move with a menu, NPC or portal on the lobby.
4. Use strong AuthMe passwords for staff accounts and never give OP by username alone. Use the console for `/op`.
5. Keep the login world tiny and safe (void or small platform, adventure mode, no mobs).
6. Optional: **SkinsRestorer** so cracked players have skins.

`bash doctor.sh` will fail loudly if AuthMe is missing or a backend can be reached from outside.

---

## Eaglercraft

1. Put **EaglerXServer** in `proxy/plugins/` (the proxy, not the backends). Eaglercraft players use the same IP and port as Java players.
2. Optional add-ons in the same folder: **EaglerXRewind** (Eaglercraft 1.5.2), **EaglerMOTD**, **EaglerWeb**.
3. After the first start, EaglerXServer generates a listener config. Make sure its `inject_address` matches the Velocity listener (`0.0.0.0:25565`). The generated file has comments explaining each option.
4. Keep view distance at 6 to 8. Eaglercraft players are often on slow connections and can get "End of stream" errors otherwise.
5. Players still need an Eaglercraft client (a website or the offline HTML file). EaglerWeb can host files from your server address.
6. Do **not** install EaglerXServer on the Paper backends. It is only maintained for Bukkit up to 1.17.

---

## Adding servers

```bash
bash new-server.sh bedwars 25569 3G
bash download-jars.sh          # puts paper.jar in the new folder
```

That creates the folder, sets the port and MOTD, fills in the secret, and registers `bedwars` in `proxy/velocity.toml`. Then add the minigame plugin and arenas, run it once to accept the EULA, restart the proxy, and link it from your lobby menu. Full guide: [`ADDING-SERVERS.md`](ADDING-SERVERS.md). `bash doctor.sh` and `bash start-all.sh` pick the new server up automatically.

Add as many as your machine can handle: bedwars, skywars, events, creative, practice, extra hubs.

---

## Security checklist

`bash doctor.sh` covers most of this. Before opening the server also check:

- [ ] AuthMe is on `login` and `/server` is blocked for everyone (LuckPerms on the proxy)
- [ ] Only port 25565 is open in your firewall (for example `sudo ufw allow 25565/tcp`)
- [ ] `forwarding.secret`, `paper-global.yml` and AuthMe's database are **not** in git (`git status` before every push)
- [ ] No OP given by username only
- [ ] Anti-grief (CoreProtect) and chat moderation installed

If a secret was ever pushed to GitHub, delete `proxy/forwarding.secret` and every `*/config/paper-global.yml`, run `bash setup.sh` again, and treat the old secret as leaked.

---

## Updating

- Update Paper, Velocity, ViaVersion, ViaBackwards, ViaRewind and EaglerXServer regularly, **one at a time**, testing joins after each.
- To update jars: delete the old `paper.jar` or `velocity.jar` and run `bash download-jars.sh` again.
- Paper plans to merge its config files in 26.4, so paths like `config/paper-global.yml` may change. Check Paper's release notes before upgrading.
- Back up worlds and plugin data **outside** this repo.

---

## Troubleshooting

Run `bash doctor.sh` first. It catches most of these.

| Problem | Likely cause / fix |
|---------|-------------------|
| Kicked on join, "Unable to connect to world server" | Missing or wrong forwarding secret. Every backend's `config/paper-global.yml` must match `proxy/forwarding.secret`. |
| Players join without logging in | Backend reachable directly, or `/server` allowed. Firewall the backend ports and block `/server`. |
| Not sent to the lobby after `/login` | AuthMe `Hooks` settings missing, or the lobby is not named `lobby` in `velocity.toml`. |
| Skins missing | Cracked players have no skins by default. Install SkinsRestorer. |
| Eaglercraft can't connect | EaglerXServer on the proxy, `inject_address` matches the Velocity listener, client uses the right address. |
| 1.8.9 client can't join | ViaVersion, ViaBackwards and ViaRewind all installed on the proxy and up to date. |
| Chat error or "invalid signature" | `enforce-secure-profile=false` on every backend and `force-key-authentication = false` in Velocity. |
| Lag | One backend is out of RAM or CPU. Give busy servers more RAM or move them to another machine. |
| Server won't start on 26.3 | Wrong Java. `java -version` must show 25. |
| `download-jars.sh` fails | No stable build yet for that version, or the network blocks PaperMC. Download by hand from papermc.io/downloads. |

---

## FAQ

**Does this work for any server name?** Yes. `setup.sh` asks for it and fills it into the MOTDs.

**Can I use it for a premium (paid accounts only) server?** Yes. Set `online-mode = true` in `velocity.toml`. You lose cracked and Eaglercraft players, so keep AuthMe if you allow either.

**Where do plugin jars go?** Into each server's `plugins/` folder. See [`plugins.md`](plugins.md) for what goes where and the official download pages.

**Why aren't plugins downloaded automatically?** Plugin licenses and download pages vary, and only Paper and Velocity have one official, stable download service. Use the links in `plugins.md`.

**Do I need to open the backend ports?** No, and you must not. Only 25565.

**Can I run the servers on different machines?** Yes, but then bind the backends to a private network address instead of `127.0.0.1` and firewall them so only the proxy can connect. Keep `doctor.sh` warnings in mind: it expects `127.0.0.1`.

---

Every plugin has its own license. Download them from the official pages in `plugins.md`; do not re-upload jars to this repo. This template is MIT licensed, see [`LICENSE`](LICENSE). Contributions welcome, see [`CONTRIBUTING.md`](CONTRIBUTING.md).
