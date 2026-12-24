# Flappy

Flappy Bird in LÖVE2D with a Slack bot that DMs new high scores.

## Folders

- `game/` - LÖVE2D game (`main.lua`, `bird.png`, `pipe.png`)
- `flappy-bot/` - Slack bot

## Run the game

```bash
love game
```

Enter your Slack user ID (optional) and press **Enter**. Press **Space** or **Up** to fly.

## Run the bot

```bash
cd flappy-bot
npm install
```

Rename `flappy-bot/.env.example` to `flappy-bot/.env`:

```env
SLACK_BOT_TOKEN=xoxb...
SLACK_SIGNING_SECRET=...
```

Then start it:

```bash
npm run dev
```