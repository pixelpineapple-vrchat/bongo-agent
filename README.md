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

## Smart mode (real AI brain) 🧠
Smart mode is ON by default with **no key needed** (free Kilo Gateway AI,
with Pollinations as backup). Replies usually take a few seconds.

Want it faster? Use a free Groq key instead:
1. Get a free key at https://console.groq.com/keys
2. Windows cmd: `setx GROQ_API_KEY "your-key-here"` then close and reopen cmd
3. Linux: `export GROQ_API_KEY="your-key-here"`

Never share your API key with anyone or put it in the repo.
