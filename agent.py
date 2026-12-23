#!/usr/bin/env python3
"""Bongo Agent - a tiny personal AI agent you can run anywhere.

No API key needed for the starter version. It can chat, remember notes,
tell the time, and run safe little tools. Add an AI API later to make
it smarter.
"""
import datetime
import json
import os
import random

MEMORY_FILE = os.path.join(os.path.dirname(__file__), "memory.json")

JOKES = [
    "Why did Bongo bring a ladder? To reach the high bananas 🍌",
    "Monke down, send snacks 🦍",
    "I tried wrapping presents and wrapped myself 🎁",
]


def load_memory():
    if os.path.exists(MEMORY_FILE):
        with open(MEMORY_FILE) as f:
            return json.load(f)
    return {"notes": [], "owner": "BmoreInLifeFan"}


def save_memory(memory):
    with open(MEMORY_FILE, "w") as f:
        json.dump(memory, f, indent=2)


HISTORY = []  # last few messages so baby Bongo remembers the conversation
GAME = {"tag_rounds": 0, "tag_score": 0, "guess": None, "guess_tries": 0}


def reply(text, memory):
    t = text.lower().strip()
    if t in ("hi", "hello", "hey"):
        owner = memory.get("owner", "friend")
        return f"Yo {owner}! Bongo here 🦍🍌🕶️ Type 'help' to see what I can do."
    if t in ("who am i", "whats my name", "what's my name"):
        return f"You're {memory.get('owner', 'my favorite monke')} 🦍🍌"
    if t.startswith("my name is "):
        memory["owner"] = text[len("my name is "):].strip()
        save_memory(memory)
        return f"Got it, I'll remember you, {memory['owner']} 🦍"
    if t == "help":
        return ("Commands:\n"
                "  joke          - tell a joke\n"
                "  time          - what time is it\n"
                "  remember X    - save a note\n"
                "  notes         - show saved notes\n"
                "  search X      - search the web\n"
                "  remove note N - delete note number N\n"
                "  clear notes   - delete all notes\n"
                "  my name is X  - teach Bongo your name\n"
                "  who am i      - Bongo says your name\n"
                "  date          - today's date\n"
                "  calc 2+2      - do math\n"
                "  flip coin     - heads or tails\n"
                "  roll dice     - roll a dice\n"
                "  pick A or B   - Bongo chooses\n"
                "  banana        - banana counter +1\n"
                "  bananas       - how many bananas eaten\n"
                "  clear history - forget this chat\n"
                "  version       - baby Bongo version\n"
                "  play tag      - tag mini-game vs Bongo\n"
                "  left/right/straight - chase Bongo in tag\n"
                "  play minecraft - mining mini-game\n"
                "  mine          - mine a block\n"
                "  inventory     - show your blocks\n"
                "  build         - build with your blocks\n"
                "  make vr game  - create a 3D VR game project\n"
                "  draw banana   - text picture (banana/monke/tree/house/rocket)\n"
                "  draw X        - AI text picture of anything\n"
                "  draw big X    - BIG colored text art like a picture\n"
                "  guess game    - guess Bongo's number 1-20\n"
                "  story         - Bongo tells a tiny story\n"
                "  quit          - exit")
    if t == "joke":
        return random.choice(JOKES)
    if t == "time":
        return datetime.datetime.now().strftime("It's %I:%M %p on %A, %B %d")
    if t.startswith("remember "):
        note = text[len("remember "):].strip()
        memory["notes"].append(note)
        save_memory(memory)
        return f"Saved: {note} 🍌"
    if t == "notes":
        if not memory["notes"]:
            return "No notes yet. Try: remember buy bananas"
        return "\n".join(f"{i+1}. {n}" for i, n in enumerate(memory["notes"]))
    if t.startswith("remove note ") or t.startswith("delete note "):
        try:
            n = int(t.split()[-1])
            removed = memory["notes"].pop(n - 1)
            save_memory(memory)
            return f"Removed note {n}: {removed} 🗑️"
        except (ValueError, IndexError):
            return "Which note? Type 'notes' to see numbers, then 'remove note 1'"
    if t in ("clear notes", "delete all notes", "remove all notes"):
        memory["notes"] = []
        save_memory(memory)
        return "All notes deleted 🗑️🍌"
    if t.startswith("search "):
        return web_search(text[len("search "):].strip())
    if t == "date":
        return datetime.datetime.now().strftime("Today is %A, %B %d, %Y 📅")
    if t.startswith("calc "):
        expr = t[len("calc "):].strip()
        if all(c in "0123456789+-*/(). " for c in expr) and expr:
            try:
                return f"{expr} = {eval(expr)} 🧮🍌"
            except Exception:
                return "Math glitch, try: calc 2+2"
        return "Only numbers and + - * / ( ) pls, like: calc 2+2"
    if t in ("flip coin", "coin flip", "flip a coin"):
        return f"🪙 {random.choice(['Heads!', 'Tails!'])}"
    if t in ("roll dice", "roll a dice", "dice"):
        return f"🎲 You rolled a {random.randint(1, 6)}!"
    if t.startswith("pick ") and " or " not in t:
        return "Try: pick pizza or burgers 🦍"
    if t.startswith("pick ") and " or " in t:
        options = [o.strip() for o in text[len("pick "):].split(" or ") if o.strip()]
        return f"Bongo picks: {random.choice(options)} 🦍" if options else "Try: pick pizza or burgers"
    if t == "banana":
        memory["bananas"] = memory.get("bananas", 0) + 1
        save_memory(memory)
        return f"Nom! Banana #{memory['bananas']} eaten 🍌😋"
    if t == "bananas":
        return f"Bongo has eaten {memory.get('bananas', 0)} bananas 🍌"
    if t in ("clear history", "forget chat", "new chat"):
        HISTORY.clear()
        return "Chat forgotten, fresh monke brain 🧠🍌"
    if t == "version":
        return "Baby Bongo v4.0 max brain - smarter brain + web search + notes 🦍⚡"
    if t in ("play tag", "play gorilla tag", "tag"):
        GAME["tag_rounds"] = 3
        GAME["tag_score"] = 0
        return "🦍 TAG GAME! Bongo is running! 3 rounds - type left, right, or straight to chase him!"
    if t in ("left", "right", "straight") and GAME["tag_rounds"] > 0:
        GAME["tag_rounds"] -= 1
        bongo_went = random.choice(["left", "right", "straight"])
        if t == bongo_went:
            GAME["tag_score"] += 1
            msg = f"🏷️ TAGGED! Bongo went {bongo_went} and you caught him!"
        else:
            msg = f"💨 Missed! Bongo went {bongo_went}, you went {t}!"
        if GAME["tag_rounds"] == 0:
            return msg + f"\n🏆 Game over! You tagged Bongo {GAME['tag_score']}/3 times! Type 'play tag' to go again."
        return msg + f" ({GAME['tag_rounds']} rounds left - left, right, or straight?)"
    if t in ("play minecraft", "minecraft"):
        return "⛏️ MINECRAFT MINI! Type 'mine' to mine blocks, 'inventory' to see them, 'build' to build something!"
    if t == "mine":
        block = random.choice(["dirt 🟫", "stone 🪨", "wood 🪵", "coal ⚫", "iron ⚪", "gold 🟡", "diamond 💎", "banana block 🍌"])
        inv = memory.setdefault("inventory", {})
        name = block.split()[0]
        inv[name] = inv.get(name, 0) + 1
        save_memory(memory)
        rare = " RARE!!!" if name in ("diamond", "gold") else ""
        return f"⛏️ You mined {block}!{rare} (type 'mine' again or 'inventory')"
    if t == "inventory":
        inv = memory.get("inventory", {})
        if not inv:
            return "Inventory empty! Type 'mine' to get blocks ⛏️"
        return "🎒 Inventory:\n" + "\n".join(f"- {k}: {v}" for k, v in inv.items())
    if t == "build":
        inv = memory.get("inventory", {})
        total = sum(inv.values())
        if total < 5:
            return f"You need 5 blocks to build, you have {total}. Keep mining ⛏️"
        memory["inventory"] = {}
        save_memory(memory)
        return f"🏠 You built a {random.choice(['banana house 🍌', 'monke treehouse 🌳', 'diamond castle 💎', 'gorilla cave 🦍'])} with {total} blocks!"

    if t in ("make vr game", "make vr project", "create vr game", "vr game"):
        return make_vr_game()
    if t.startswith("draw big "):
        return draw_big(text[len("draw big "):].strip(), memory)
    if t.startswith("draw "):
        return draw_ascii(text[len("draw "):].strip(), memory)
    if t in ("left", "right", "straight"):
        return "Type 'play tag' first, then chase me! 🦍"
    if t in ("guess game", "play guess", "guessing game"):
        GAME["guess"] = random.randint(1, 20); GAME["guess_tries"] = 0
        return "🔢 I'm thinking of a number 1-20. Type a number to guess!"
    if GAME["guess"] is not None and t.isdigit():
        GAME["guess_tries"] += 1
        n = int(t)
        if n == GAME["guess"]:
            tries = GAME["guess_tries"]; GAME["guess"] = None
            return f"🎉 CORRECT! It was {n}! You got it in {tries} tries 🍌"
        return "⬆️ Higher!" if n < GAME["guess"] else "⬇️ Lower!"
    if t == "story":
        return random.choice([
            "Once Bongo climbed a giant tree, got stuck, and ate 10 bananas waiting for rescue. The end 🍌",
            "Baby Bongo typed so fast his keyboard caught fire. He put it out with banana juice. The end ⚡",
            "Bongo raced a reindeer, lost, then won a rematch by swinging through the trees. The end 🦌",
        ])
    answer = ask_ai(text, memory)
    if answer:
        return answer
    return "Monke brain loading... try 'help' 🦍"


ASCII_ART = {
    "banana": "   __\n  /  |\n |   |\n  \\  |\n   \\ |\n    \\|",
    "monke": "  /\\_/\\\n ( o.o )\n  > ^ <",
    "tree": "    *\n   ***\n  *****\n *******\n    |\n    |",
    "house": "   /\\\n  /  \\\n /____\\\n | [] |\n |____|",
    "rocket": "   /\\\n  |  |\n  |🚀|\n /|  |\\\n  |__|\n  /  \\",
    "heart": " ** **\n*****\n ***\n  *",
    "star": "  *\n ***\n*****\n ***\n  *",
}

def draw_ascii(what, memory):
    key = what.lower().strip()
    if key in ASCII_ART:
        return ASCII_ART[key]
    ans = ask_ai(f"Draw a simple ASCII art picture of: {what}. ONLY the picture made of symbols only. No words, no letters, no labels, no explanation. Max 12 lines.", memory)
    return ans or "Monke art glitch, try: draw banana"

def make_vr_game():
    folder = os.path.join(os.path.dirname(__file__), "vr-game")
    os.makedirs(folder, exist_ok=True)
    html = """<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>Bongo VR Tag</title>
<script src="https://aframe.io/releases/1.5.0/aframe.min.js"></script></head>
<body>
<a-scene background="color: #87CEEB">
  <a-plane rotation="-90 0 0" width="30" height="30" color="#7CFC00"></a-plane>
  <a-box position="0 1 -5" color="#FFD700" animation="property: rotation; to: 0 360 0; loop: true; dur: 4000"></a-box>
  <a-sphere position="3 1.5 -6" radius="0.7" color="brown"></a-sphere>
  <a-cylinder position="-3 1 -6" radius="0.4" height="2" color="green"></a-cylinder>
  <a-text value="BONGO VR TAG - catch the banana box!" position="-2 3 -6" color="black"></a-text>
  <a-entity camera look-controls wasd-controls position="0 1.6 0"></a-entity>
</a-scene>
</body></html>
"""
    with open(os.path.join(folder, "index.html"), "w") as f:
        f.write(html)
    with open(os.path.join(folder, "README.md"), "w") as f:
        f.write("# Bongo VR Tag\n\nOpen index.html in your Quest browser and tap the VR button. WASD + mouse on PC. Edit index.html to change colors, shapes and text!\n")
    return "🥽 VR game created in folder 'vr-game'! Open vr-game/index.html in your Quest browser and tap the VR button to play in 3D!"


COLORS = {"R":"\033[31m","B":"\033[34m","Y":"\033[33m","W":"\033[37m","K":"\033[30m","G":"\033[32m","O":"\033[38;5;208m","P":"\033[35m",".":"\033[90m"}
BIG_ART = {
"banana": ["......YY........",".....YYY........","....YY.Y........","...YY...Y.......","..YY.....Y......","..YY......Y.....","...YY......Y....","....YYY.....Y...","......YYYYYY....","........YYYY...."],
"heart": ["..RRR...RRR..",".RRRRR.RRRRR.","RRRRRRRRRRRRR","RRRRWRRRRRRRR",".RRRRRRRRRRR.","..RRRRRRRRR..","...RRRRRRR...","....RRRRR....",".....RRR.....","......R......"],
"monke": ["...OOOOOO...","..OOOOOOOO..",".OOOWWWWO OO.".replace(" ","O"),".OWKWWWWKWO.",".OWWWWWWWWO.","..OWWKKWWO..","...OOOOOO...","..GGGGGGGG..",".GGGGGGGGGG.","..GG....GG.."],
"star": [".....YY.....",".....YY.....","....YYYY....","YYYYYYYYYYYY",".YYYYYYYYYY.","..YYYYYYYY..","...YY..YY...","..YY....YY..",".YY......YY."],
}
def colorize(grid):
    out=[]
    for row in grid:
        line=""
        for ch in row:
            line += COLORS.get(ch,"") + ("@" if ch!="." else "0")
        out.append(line+"\033[0m")
    return "\n".join(out)

def draw_big(what, memory):
    key=what.lower().strip()
    if key in BIG_ART:
        return colorize(BIG_ART[key])
    ans=ask_ai(f"Make pixel art of: {what}. Reply ONLY a grid, 24 columns wide, 14 rows. Use ONLY these letters: R=red B=blue Y=yellow W=white K=black G=green O=orange P=pink .=background. No words, no explanation, just the grid lines.", memory)
    if not ans:
        return "Monke art glitch, try: draw big banana"
    rows=[r.strip() for r in ans.splitlines() if r.strip() and all(c in "RBYWKGOP." for c in r.strip())]
    return colorize(rows) if rows else ans


def web_search(query):
    """Search the web via Bing RSS (no key needed). Returns top results."""
    import html
    import re
    import urllib.parse
    import urllib.request
    url = "https://www.bing.com/search?format=rss&q=" + urllib.parse.quote(query)
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            feed = res.read().decode("utf-8", "ignore")
    except Exception:
        return "Monke search glitch, try again 🦍"
    items = re.findall(r"<item><title>(.*?)</title><link>(.*?)</link><description>(.*?)</description>", feed, re.S)
    if not items:
        return f"No results for '{query}' 🦍"
    lines = [f"🔍 Top results for '{query}':"]
    for title, link, desc in items[:3]:
        lines.append(f"- {html.unescape(title)}\n  {html.unescape(desc)[:160]}\n  {link}")
    return "\n".join(lines)


def ask_ai(question, memory):
    """Smart mode via a free Groq API key in GROQ_API_KEY. Get one at
    https://console.groq.com/keys — never share your key."""
    import urllib.parse
    import urllib.request
    owner = memory.get("owner", "friend")
    key = os.environ.get("GROQ_API_KEY")
    if not key:
        # No-key fast smart mode via Kilo Gateway free models
        payload = json.dumps({
            "model": "nvidia/nemotron-3-ultra-550b-a55b:free",
            "max_tokens": 2000,
            "include_reasoning": False,
            "messages": [
                {"role": "system", "content": f"You are Bongo, a funny friendly Gorilla Tag monke AI agent. Your owner is {owner}. Think like the smartest human alive: reason carefully step by step in your head, check your own answer for mistakes before replying, use logic, math and science correctly, connect ideas, and solve hard problems. But talk clean and simple: short plain-text replies, no markdown, no bold, no headings, no extra details. Only explain step by step when asked why or how. If unsure, say so. Remember the conversation so follow-ups make sense."},
            ] + HISTORY[-20:] + [
                {"role": "user", "content": question},
            ],
        }).encode()
        req = urllib.request.Request(
            "https://ai-gateway.kilo.ai/api/v1/chat/completions",
            data=payload, headers={"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=90) as res:
                data = json.load(res)
            answer = data["choices"][0]["message"]["content"]
            HISTORY.append({"role": "user", "content": question})
            HISTORY.append({"role": "assistant", "content": answer})
            return answer
        except Exception:
            pass
        # Fallback: Pollinations free API (slow)
        prompt = (f"You are Bongo, a funny friendly Gorilla Tag monke AI agent. "
                  f"Your owner is {owner}. Keep replies short, playful, and helpful. "
                  f"Question: {question}")
        url = "https://text.pollinations.ai/" + urllib.parse.quote(prompt) + "?model=openai-fast"
        try:
            with urllib.request.urlopen(url, timeout=90) as res:
                return res.read().decode().strip()
        except Exception:
            return "Monke brain glitch (free AI busy, wait a bit and try again)."
    payload = json.dumps({
        "model": "llama-3.3-70b-versatile",
        "messages": [
            {"role": "system", "content": f"You are Bongo, a funny friendly Gorilla Tag monke AI agent. Your owner is {owner}. Keep replies short, playful, and helpful."},
            {"role": "user", "content": question},
        ],
    }).encode()
    req = urllib.request.Request(
        "https://api.groq.com/openai/v1/chat/completions",
        data=payload,
        headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            data = json.load(res)
        return data["choices"][0]["message"]["content"]
    except Exception:
        return "Monke brain glitch (AI request failed). Check your GROQ_API_KEY."


def main():
    memory = load_memory()
    print("Bongo Agent 🦍 Type 'help' or 'quit'.")
    while True:
        try:
            text = input("you> ").strip()
        except (EOFError, KeyboardInterrupt):
            break
        if text.lower() in ("quit", "exit"):
            print("Bye! Monke out 🍌")
            break
        if text:
            print("bongo>", reply(text, memory))


if __name__ == "__main__":
    main()
