# Security

This template runs cracked (offline-mode) networks, which are easy to take over if set up wrong.
The most important rules:

1. Run AuthMe on the `login` server and block `/server` for everyone (see `luckperms-commands.txt`).
2. Only expose port 25565. Backends stay on `127.0.0.1`.
3. Never commit `forwarding.secret` or `paper-global.yml`. If you did, regenerate the secret.
4. Run `bash doctor.sh` after every change.

**Found a security problem in this template?** Please open a GitHub issue titled "Security" without posting any real server IPs, secrets or passwords, or use GitHub's private vulnerability reporting if it is enabled on the repo.
