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
