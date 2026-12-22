# ChatVN

ChatVN — Flask + SQLite web chat and social feed.

## Included deployment files

- `app.py` — application source.
- `Dockerfile` — container image for Fly.io.
- `fly.toml` — Fly.io app configuration.
- `requirements.txt` — Python dependencies.
- `DEPLOY_VI.md` — deployment guide in Vietnamese.

## Important

- Set `SECRET_KEY` and `ADMIN_PASSWORD` with your host's secret manager. Do not commit secrets.
- SQLite runtime data belongs on the mounted persistent volume at `/data`.
- Keep a single app machine while using a local SQLite database, unless the database architecture is changed to a shared database service.
- Never commit `chat.db`, `.env`, or other runtime data.
