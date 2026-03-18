#!/usr/bin/env bash

CONFIG_FILES="$HOME/.ssh/config.d/*"
HISTORY_FILE="$HOME/.ssh/ss_history"

if [ "$1" = "update" ]; then
  git -C "$HOME/.ss-tool" pull
  exit 0
fi

hosts=$(grep -h "^Host " $CONFIG_FILES 2>/dev/null \
  | awk '{for(i=2;i<=NF;i++) print $i}' \
  | grep -v '\*' \
  | sort -u)

[ -z "$hosts" ] && echo "No hosts found" && exit 1

# 최근 접속 정렬
if [ -f "$HISTORY_FILE" ]; then
  hosts=$(printf "%s\n%s\n" "$(cat $HISTORY_FILE)" "$hosts" \
    | awk '!seen[$0]++')
fi

# 선택
target=$(echo "$hosts" | fzf \
  --height=40% \
  --layout=reverse \
  --border \
  --prompt="🌐 Select Server > " \
  --pointer="👉" \
  --marker="✔" \
  --color=fg:#c0caf5,bg:#1a1b26,hl:#7aa2f7 \
  --color=fg+:#c0caf5,bg+:#283457,hl+:#7dcfff \
  --color=info:#a9b1d6,prompt:#7dcfff,pointer:#7dcfff \
  --color=marker:#9ece6a,spinner:#9ece6a,header:#9ece6a \
  --preview "awk '\
\$1 == \"Host\" && \$2 == \"{}\" {flag=1} \
flag && \$1 == \"Host\" && \$2 != \"{}\" {flag=0} \
flag \
' $CONFIG_FILES 2>/dev/null" \
  --preview-window=right:60%:wrap \
  --header="ENTER: connect | ESC: exit"
)

# 종료 처리
[ -z "$target" ] && exit 0

# 접속 기록 저장
mkdir -p ~/.ssh
{ echo "$target"; grep -v "^$target$" "$HISTORY_FILE" 2>/dev/null; } | head -n 50 > "$HISTORY_FILE"

echo "🚀 Connecting to $target..."
exec ssh "$target"
