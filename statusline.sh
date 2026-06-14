#!/bin/sh
input=$(cat)

# Cyberpunk palette (24-bit true color)
ESC=$(printf '\033')
BLUE="${ESC}[1;38;2;0;229;255m"     # electric cyan-blue
PURPLE="${ESC}[1;38;2;186;104;255m"  # neon purple
RED="${ESC}[1;38;2;255;42;102m"      # neon pink-red
YELLOW="${ESC}[1;38;2;252;238;10m"   # cyberpunk neon yellow
RESET="${ESC}[0m"
SEP="${YELLOW} | ${RESET}"

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')

branch=""
if [ -n "$cwd" ] && [ -d "$cwd" ]; then
  branch=$(git -C "$cwd" symbolic-ref --quiet --short HEAD 2>/dev/null)
  if [ -z "$branch" ]; then
    short=$(git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
    [ -n "$short" ] && branch="detached@$short"
  fi
fi

read -r in_tok cc_tok cr_tok ctx_size <<EOF
$(echo "$input" | jq -r '[
  .context_window.current_usage.input_tokens // 0,
  .context_window.current_usage.cache_creation_input_tokens // 0,
  .context_window.current_usage.cache_read_input_tokens // 0,
  .context_window.context_window_size // 0
] | @tsv')
EOF

ctx_seg=""
if [ "${ctx_size:-0}" -gt 0 ] 2>/dev/null; then
  used_tokens=$((in_tok + cc_tok + cr_tok))
  if [ "$used_tokens" -gt 0 ]; then
    tok_display=$(awk -v t="$used_tokens" 'BEGIN {if (t>=1000) printf "%.1fk", t/1000; else printf "%d", t}')
    ctx_display=$(awk -v s="$ctx_size" 'BEGIN {if (s>=1000) printf "%.0fk", s/1000; else printf "%d", s}')
    pct=$(awk -v t="$used_tokens" -v s="$ctx_size" 'BEGIN {printf "%.0f", t*100/s}')
    ctx_seg="${BLUE}ctx:${tok_display}/${ctx_display} (${pct}%)${RESET}"
  fi
fi

parts=""
[ -n "$cwd" ]     && parts="${RED}${cwd}${RESET}"
[ -n "$branch" ]  && parts="${parts}${SEP}${PURPLE}${branch}${RESET}"
[ -n "$ctx_seg" ] && parts="${parts}${SEP}${ctx_seg}"

printf '%s' "$parts"
