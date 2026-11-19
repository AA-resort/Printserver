# printserver

This project is for managing the HP Linux print server "printserver" from the user's PC (msi).

## Connection
- printserver is on the user's Tailscale network; reach it with: ssh <user>@printserver
- Run all server commands over SSH (e.g. ssh <user>@printserver "command").
- Replace <user> with the server login once confirmed.

## What runs on it
- Self-hosted Obico server (3D print monitoring) for the Elegoo Neptune 4 Plus.

## Rules
- Ask before restarting services, rebooting, or deleting anything on the server.
- Keep scripts and config copies for the server in this folder and commit them to git.
- Never commit passwords, SSH keys or tokens (this repo may be public).
