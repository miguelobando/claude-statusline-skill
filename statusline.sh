#!/bin/bash
# Statusline de Claude Code — inspirado en Powerlevel10k (dir · git · modelo · ctx · rate limits)
input=$(cat)
jq_bin=/usr/bin/jq

MODEL=$(echo "$input"      | "$jq_bin" -r '.model.display_name // "Claude"')
CWD=$(echo "$input"        | "$jq_bin" -r '.workspace.current_dir // .cwd // ""')
REPO=$(echo "$input"       | "$jq_bin" -r '.workspace.repo | if . then .owner + "/" + .name else empty end')
GIT_WT=$(echo "$input"     | "$jq_bin" -r '.workspace.git_worktree // empty')
CTX=$(echo "$input"        | "$jq_bin" -r '.context_window.used_percentage // empty')
FIVE_H=$(echo "$input"     | "$jq_bin" -r '.rate_limits.five_hour.used_percentage // empty')
WEEK=$(echo "$input"       | "$jq_bin" -r '.rate_limits.seven_day.used_percentage // empty')
FIVE_H_RESET=$(echo "$input" | "$jq_bin" -r '.rate_limits.five_hour.resets_at // empty')
WEEK_RESET=$(echo "$input"   | "$jq_bin" -r '.rate_limits.seven_day.resets_at // empty')

# Abrevia el directorio: reemplaza $HOME con ~
short_dir() {
  local d="$1"
  local home="$HOME"
  case "$d" in
    "$home") echo "~" ;;
    "$home"/*) echo "~${d#$home}" ;;
    *) echo "$d" ;;
  esac
}

# Formatea un epoch Unix a hora legible (macOS: date -r)
fmt_reset() {
  [ -z "$1" ] && return
  date -r "${1%.*}" '+%H:%M' 2>/dev/null
}

# Colores ANSI según umbral de uso
color_for() {
  local p=${1%.*}
  if   [ -z "$p" ];     then printf '\033[0m';
  elif [ "$p" -ge 80 ]; then printf '\033[31m';  # rojo
  elif [ "$p" -ge 50 ]; then printf '\033[33m';  # amarillo
  else                       printf '\033[32m';  # verde
  fi
}

RESET='\033[0m'
DIM='\033[2m'
BOLD='\033[1m'
CYAN='\033[36m'
BLUE='\033[34m'

SEP="${DIM} · ${RESET}"

# Segmento: directorio actual
DIR_PART=""
if [ -n "$CWD" ]; then
  DIR_PART="${CYAN}$(short_dir "$CWD")${RESET}"
fi

# Segmento: repositorio git (owner/name y worktree opcional)
GIT_PART=""
if [ -n "$REPO" ]; then
  GIT_PART="${BLUE}${REPO}${RESET}"
  [ -n "$GIT_WT" ] && GIT_PART="$GIT_PART${DIM}:${GIT_WT}${RESET}"
fi

# Segmento: modelo
MODEL_PART="${DIM}${MODEL}${RESET}"

# Ensamblar partes no vacías
OUT=""
for part in "$DIR_PART" "$GIT_PART" "$MODEL_PART"; do
  [ -z "$part" ] && continue
  if [ -z "$OUT" ]; then
    OUT="$part"
  else
    OUT="$OUT${SEP}$part"
  fi
done

# Contexto usado
if [ -n "$CTX" ]; then
  OUT="$OUT${SEP}$(color_for "$CTX")ctx $(printf '%.0f' "$CTX")%${RESET}"
fi

# Rate limits
if [ -n "$FIVE_H" ]; then
  OUT="$OUT${SEP}$(color_for "$FIVE_H")5h $(printf '%.0f' "$FIVE_H")%${RESET}"
  R=$(fmt_reset "$FIVE_H_RESET"); [ -n "$R" ] && OUT="$OUT${DIM} ↻$R${RESET}"
fi
if [ -n "$WEEK" ]; then
  OUT="$OUT${SEP}$(color_for "$WEEK")7d $(printf '%.0f' "$WEEK")%${RESET}"
  R=$(fmt_reset "$WEEK_RESET"); [ -n "$R" ] && OUT="$OUT${DIM} ↻$R${RESET}"
fi

printf '%b\n' "$OUT"
