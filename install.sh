#!/usr/bin/env bash
# Install Bongo Agent on Linux / macOS
set -e
echo "Installing Bongo Agent 🦍"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 not found. Install it first:"
  echo "  Ubuntu/Debian: sudo apt install python3"
  echo "  Fedora:        sudo dnf install python3"
  echo "  Arch:          sudo pacman -S python"
  exit 1
fi

INSTALL_DIR="$HOME/.local/share/bongo-agent"
BIN_DIR="$HOME/.local/bin"
mkdir -p "$INSTALL_DIR" "$BIN_DIR"
cp "$(dirname "$0")/agent.py" "$INSTALL_DIR/agent.py"

cat > "$BIN_DIR/bongo-agent" <<EOF
#!/usr/bin/env bash
exec python3 "$INSTALL_DIR/agent.py" "\$@"
EOF
chmod +x "$BIN_DIR/bongo-agent"

echo "Done! Run it with:  bongo-agent"
echo "(If that doesn't work, add ~/.local/bin to your PATH, or run: python3 $INSTALL_DIR/agent.py)"
