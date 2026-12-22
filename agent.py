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
        return "\n".join(f"- {n}" for n in memory["notes"])
    return "Monke brain loading... try 'help' 🦍"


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
