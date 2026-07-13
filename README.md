# Lucky Energy Field YouTube 24/7 Live

This project streams a static cover image plus looping audio to YouTube Live using FFmpeg.

It is designed for a VPS or cloud server that can stay online 24/7. Do not use GitHub Actions for the actual livestream: Actions jobs have runtime limits and are not suitable for always-on YouTube streaming.

## Included Media

- `assets/lucky-energy-field.mp3` - looping livestream audio
- `assets/cover.png` - original cover
- `assets/cover-1920x1080.jpg` - 1080p streaming cover generated from the original image

## YouTube Setup

1. Open YouTube Studio.
2. Go to **Create > Go live**.
3. Create a stream.
4. Copy the **Stream key**.
5. Do not share this key publicly.

## Local Setup

Copy the environment file:

```bash
cp .env.example .env
```

Edit `.env` and paste your YouTube stream key:

```bash
YOUTUBE_STREAM_KEY=your-stream-key-here
```

Start streaming:

```bash
docker compose up --build
```

Stop streaming:

```bash
docker compose down
```

## Server Deployment

On a VPS with Docker installed:

```bash
git clone <your-github-repo-url>
cd yt-live-24x7
cp .env.example .env
nano .env
docker compose up --build -d
```

Check logs:

```bash
docker compose logs -f
```

Restart:

```bash
docker compose restart
```

## Optional systemd Service

Copy `docs/systemd.service.example` to your server:

```bash
sudo cp docs/systemd.service.example /etc/systemd/system/yt-live-24x7.service
sudo systemctl daemon-reload
sudo systemctl enable yt-live-24x7
sudo systemctl start yt-live-24x7
```

## Recommended YouTube Metadata

Title:

```text
財富與好運自動靠近｜開運爵士冥想音樂・睡眠放鬆
```

Description:

```text
讓財富與好運慢慢靠近。這是一段適合睡眠、冥想、放鬆、祈願與背景播放的開運爵士冥想音樂。

適合：
・睡前放鬆
・冥想與顯化
・工作與讀書背景
・吸引好運與財富能量

願你平靜、順利、豐盛。
```

Tags:

```text
開運音樂, 財富音樂, 好運音樂, 冥想音樂, 睡眠音樂, 放鬆音樂, 顯化音樂, 爵士冥想, healing music, meditation music, sleep music, abundance music
```

## Notes

- Keep `.env` private. It contains your YouTube stream key.
- If the stream disconnects, Docker restarts it automatically with `restart: unless-stopped`.
- YouTube may still stop streams because of platform policies, account status, network issues, copyright checks, or server downtime.
- For true 24/7 operation, use a stable VPS with enough bandwidth and monitoring.

## Experimental GitHub Actions Relay

This repository also includes an experimental GitHub Actions relay workflow:

```text
.github/workflows/youtube-live-relay.yml
```

Important: GitHub Actions is not a true 24/7 livestream host. Runs can be delayed, canceled, rate-limited, or stopped by GitHub. This relay is best-effort only.

### Required Secrets

In your GitHub repository, open:

```text
Settings > Secrets and variables > Actions > New repository secret
```

Add this secret:

```text
YOUTUBE_STREAM_KEY
```

Value: your YouTube stream key.

For automatic handoff, also add:

```text
GH_PAT
```

Value: a GitHub Personal Access Token that can dispatch workflows for this repository.

Without `GH_PAT`, the workflow can still run by manual start and schedule fallback, but it will not reliably hand off from one run to the next.

### Start the Relay

Open:

```text
Actions > YouTube Live Relay > Run workflow
```

The workflow streams for about 5 hours 30 minutes. About 15 minutes before it stops, it tries to dispatch the next run. A cron schedule also runs every 5 hours as a backup.

### Why the Relay May Still Stop

- GitHub-hosted Actions are not designed for permanent livestream hosting.
- Scheduled workflows can start late.
- GitHub may cancel long-running or abusive workloads.
- YouTube may reject overlapping RTMP connections during handoff.
- Network or runner failures can still break the stream.

For production-grade 24/7 streaming, use a VPS or always-on machine.
