#!/usr/bin/env bash

set -e

REPO_URL="https://github.com/dmnkx/ssh-cli.git"
INSTALL_DIR="$HOME/.ss-tool"
BIN_DIR="$HOME/bin"

echo "🚀 Installing ss tool..."

# 0. fzf 설치 (없을 경우)
if ! command -v fzf &>/dev/null; then
  echo "📌 fzf not found. Installing..."
  case "$(uname -s)" in
    Darwin)
      if command -v brew &>/dev/null; then
        brew install fzf
      else
        echo "❌ Homebrew required. Install from https://brew.sh"
        exit 1
      fi
      ;;
    Linux)
      if command -v apt-get &>/dev/null; then
        sudo apt-get update && sudo apt-get install -y fzf
      elif command -v dnf &>/dev/null; then
        sudo dnf install -y fzf
      elif command -v pacman &>/dev/null; then
        sudo pacman -S --noconfirm fzf
      else
        echo "❌ Install fzf manually: https://github.com/junegunn/fzf"
        exit 1
      fi
      ;;
    *)
      echo "❌ Install fzf manually: https://github.com/junegunn/fzf"
      exit 1
      ;;
  esac
  echo "✅ fzf installed"
else
  echo "✅ fzf already installed"
fi

# 1. clone or update
if [ -d "$INSTALL_DIR" ]; then
  echo "📦 Updating existing install..."
  git -C "$INSTALL_DIR" pull
else
  echo "📦 Cloning repository..."
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

# 2. bin 디렉토리 생성
mkdir -p "$BIN_DIR"

# 3. symlink 생성
ln -sf "$INSTALL_DIR/ss" "$BIN_DIR/ss"

# 4. 실행 권한
chmod +x "$INSTALL_DIR/ss"

# ---------------------------
# 🔥 SSH config.d 설정
# ---------------------------

SSH_DIR="$HOME/.ssh"
CONFIG_D_DIR="$SSH_DIR/config.d"
CONFIG_FILE="$SSH_DIR/config"
INCLUDE_LINE="Include ~/.ssh/config.d/*"
TEST_CONF="$CONFIG_D_DIR/test.conf"

mkdir -p "$CONFIG_D_DIR"

# Include 추가 (없을 때만)
if [ -f "$CONFIG_FILE" ]; then
  if ! grep -qxF "$INCLUDE_LINE" "$CONFIG_FILE" 2>/dev/null; then
    echo "" >> "$CONFIG_FILE"
    echo "$INCLUDE_LINE" >> "$CONFIG_FILE"
    echo "✅ Include added to ~/.ssh/config"
  fi
else
  echo "$INCLUDE_LINE" >> "$CONFIG_FILE"
  chmod 600 "$CONFIG_FILE"
  echo "✅ Created ~/.ssh/config with Include"
fi

# test.conf 예제 (없을 때만 생성)
if [ ! -f "$TEST_CONF" ]; then
  cat > "$TEST_CONF" << 'EOF'
# ss 예제 — 아래 값을 실제 서버 정보로 수정하세요

# Host myserver
#     HostName 192.168.1.100
#     User deploy
#     Port 22
#     IdentityFile ~/.ssh/id_ed25519

Host example
    HostName example.com
    User ubuntu
    Port 22
EOF
  chmod 600 "$TEST_CONF"
  echo "✅ Created ~/.ssh/config.d/test.conf (example)"
else
  echo "✅ ~/.ssh/config.d/test.conf already exists (skipped)"
fi

# ---------------------------
# 🔥 쉘 선택
# ---------------------------

detect_shell() {
  basename "$SHELL"
}

choose_shell() {
  echo ""
  echo "Select your shell:"
  echo "1) bash"
  echo "2) zsh"
  echo "3) fish"
  echo "4) auto-detect (default)"

  read -p "Enter choice [1-4]: " choice

  case "$choice" in
    1) echo "bash" ;;
    2) echo "zsh" ;;
    3) echo "fish" ;;
    *) detect_shell ;;
  esac
}

SHELL_TYPE=$(choose_shell)
echo "👉 Using shell: $SHELL_TYPE"

# ---------------------------
# 🔥 PATH 설정 함수
# ---------------------------

add_path_zsh() {
  FILE="$HOME/.zshrc"
  LINE='export PATH="$HOME/bin:$PATH"'

  grep -qxF "$LINE" "$FILE" 2>/dev/null || {
    echo "$LINE" >> "$FILE"
    echo "✅ PATH added to .zshrc"
  }
}

add_path_bash() {
  FILE="$HOME/.bashrc"
  LINE='export PATH="$HOME/bin:$PATH"'

  grep -qxF "$LINE" "$FILE" 2>/dev/null || {
    echo "$LINE" >> "$FILE"
    echo "✅ PATH added to .bashrc"
  }
}

add_path_fish() {
  fish -c "set -Ux PATH \$HOME/bin \$PATH" || true
  echo "✅ PATH added to fish"
}

# ---------------------------
# 🔥 쉘별 적용
# ---------------------------

case "$SHELL_TYPE" in
  zsh) add_path_zsh ;;
  bash) add_path_bash ;;
  fish) add_path_fish ;;
  *)
    echo "⚠️ Unknown shell, skipping PATH setup"
    ;;
esac

# ---------------------------
# 완료
# ---------------------------

echo ""
echo "✅ Installation complete!"
echo ""
echo "👉 Restart your terminal or run:"

case "$SHELL_TYPE" in
  zsh) echo "   source ~/.zshrc" ;;
  bash) echo "   source ~/.bashrc" ;;
  fish) echo "   exec fish" ;;
esac

echo ""
echo "👉 Then use:"
echo "   ss"