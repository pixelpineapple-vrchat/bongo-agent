# Bongo Agent 🦍

A tiny personal AI agent. Starter version: chats, tells jokes,
remembers notes, tells the time. No API key needed.

## Run it
```bash
python3 agent.py
```

## Install on your computer

### Linux
```bash
git clone https://github.com/pixelpineapple-vrchat/bongo-agent.git
cd bongo-agent
bash install.sh
bongo-agent
```

### Windows (no Python needed)
1. Download this repo: green **Code** button → **Download ZIP**, then unzip it
2. Double-click **install.bat** (it adds Bongo Agent to your PATH)
3. Open a **new** cmd window and just type:
```
bongo-agent
```
The Windows version runs in PowerShell, which is already built into Windows.

## Give it its own computer (GitHub Codespaces)
1. Put this project in a GitHub repo
2. On GitHub, click **Code → Codespaces → Create codespace**
3. That gives your agent its own cloud Linux computer
4. In the Codespaces terminal, run `python3 agent.py`

## Make it smarter later
- Add an AI API key (OpenAI / Anthropic / etc.) as a secret
- Give it tools: web search, files, reminders
- Keep it running on a small cloud server
