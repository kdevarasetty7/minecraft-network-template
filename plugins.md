# Plugins

Jars are **not** stored in this repo. Download the latest build of each from its official page
(Modrinth, Hangar, SpigotMC, CurseForge or the author's GitHub) and put it in the folder shown.
Before installing, check that each plugin supports your Minecraft version (26.3 for backends).

## Proxy (`proxy/plugins/`)

| Plugin | Purpose | Required? |
|--------|---------|-----------|
| ViaVersion | Lets newer clients join | Yes |
| ViaBackwards | Lets older clients join | Yes |
| ViaRewind | Lets very old clients (1.8.x) join | Yes, for 1.8.9 |
| EaglerXServer | Lets Eaglercraft (browser) clients join | Yes, for Eaglercraft |
| EaglerXRewind | Eaglercraft 1.5.2 support | Optional |
| EaglerMOTD | Animated MOTD for Eaglercraft | Optional |
| EaglerWeb | Host files/website from the server address | Optional |
| LuckPerms (Velocity) | Block `/server` so nobody skips the login (see `luckperms-commands.txt`) | Strongly recommended |
| SkinsRestorer | Skins for cracked players | Recommended |

## Login (`login/plugins/`)

| Plugin | Purpose |
|--------|---------|
| AuthMe Reloaded | `/register` and `/login`. Required for cracked players. Settings: `authme-recommended.yml` |

## Lobby (`lobby/plugins/`)

| Plugin | Purpose |
|--------|---------|
| LuckPerms | Permissions and ranks |
| A chat moderation plugin (AutoMute or similar) | Mute/filter spam and swearing |
| A menu/NPC/portal plugin (your choice) | Send players to other servers |

## Survival (`survival/plugins/`)

| Plugin | Purpose |
|--------|---------|
| LuckPerms | Permissions and ranks |
| EssentialsX | `/home`, `/tpa`, `/kit`, `/msg` |
| CoreProtect | Block logging and rollbacks (anti-grief) |
| WorldGuard + WorldEdit | Protection and building tools |
| Vault | Economy and permissions bridge |

## Extra servers (examples)

Add a section here each time you create a server (bedwars, events, ...), listing its plugins.

## Notes

- Do **not** install EaglerXServer on Paper backends. Put it on the proxy.
- Check plugin configs for database passwords and API keys before committing them.
- Never commit jars. Their licenses usually don't allow redistribution and they bloat the repo.
