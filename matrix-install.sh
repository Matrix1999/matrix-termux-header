#!/data/data/com.termux/files/usr/bin/bash
# MATRIX HEADER v1.0 - custom Termux header (pure bash, no oh-my-zsh)
# Usage:  bash matrix-install.sh            install
#         bash matrix-install.sh --uninstall  remove
set -e
D="$HOME/.matrix"
RC="$HOME/.bashrc"

if [ "$1" = "--uninstall" ]; then
  rm -rf "$D" "$HOME/.hushlogin"
  sed -i '/# >>> MATRIX HEADER >>>/,/# <<< MATRIX HEADER <<</d' "$RC" 2>/dev/null || true
  echo "MATRIX header removed. Reopen Termux."
  exit 0
fi

echo "[MATRIX] installing..."
pkg install -y figlet ncurses-utils procps >/dev/null 2>&1 || true
mkdir -p "$D"
[ -f "$D/config" ] || cat > "$D/config" <<'EOF'
NAME="MATRIX"
THEME="green"
FONT="matrix"
RAIN="1"
PANEL="1"
SECURITY="1"
EOF

cat > "$D/matrix.sh" <<'EOF'
# ============================================================
#  MATRIX HEADER  -  loaded from ~/.bashrc
# ============================================================
MXDIR="$HOME/.matrix"
[ -f "$MXDIR/config" ] && . "$MXDIR/config"
NAME="${NAME:-MATRIX}"; THEME="${THEME:-green}"; FONT="${FONT:-matrix}"
RAIN="${RAIN:-1}"; PANEL="${PANEL:-1}"; SECURITY="${SECURITY:-1}"

c()  { printf '\033[38;5;%sm' "$1"; }
rs() { printf '\033[0m'; }
B()  { printf '\033[1m'; }

# ---------- themes: 6 logo gradient colors + accent + label + dim ----------
mx_theme_load() {
  case "$THEME" in
    red)    G=(52 88 124 160 196 203); AC=196; LB=210; DM=240 ;;
    blue)   G=(17 18 24 33 39 51);     AC=39;  LB=117; DM=240 ;;
    purple) G=(53 54 91 129 165 207);  AC=165; LB=183; DM=240 ;;
    gold)   G=(94 130 172 208 214 220);AC=214; LB=222; DM=240 ;;
    *)      G=(22 28 34 40 46 118);    AC=46;  LB=114; DM=240 ;;
  esac
}
mx_theme_load

# ---------- built-in MATRIX logo ----------
mx_logo_matrix() {
cat <<'L'
███╗   ███╗ █████╗ ████████╗██████╗ ██╗██╗  ██╗
████╗ ████║██╔══██╗╚══██╔══╝██╔══██╗██║╚██╗██╔╝
██╔████╔██║███████║   ██║   ██████╔╝██║ ╚███╔╝ 
██║╚██╔╝██║██╔══██║   ██║   ██╔══██╗██║ ██╔██╗ 
██║ ╚═╝ ██║██║  ██║   ██║   ██║  ██║██║██╔╝ ██╗
╚═╝     ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝  ╚═╝
L
}

mx_logo() {
  if [ "$NAME" = "MATRIX" ] && [ "$FONT" = "matrix" ]; then mx_logo_matrix
  elif command -v figlet >/dev/null; then
    f="$FONT"; [ "$f" = "matrix" ] && f="big"
    figlet -f "$f" -t -w "$COLS" "$NAME" 2>/dev/null || figlet -t -w "$COLS" "$NAME"
  else echo "$NAME"; fi
}

# ---------- helpers ----------
mx_bar() { # pct width -> colored bar
  local p=${1:-0} w=${2:-14} f e col i
  [ "$p" -gt 100 ] && p=100
  f=$(( p * w / 100 )); e=$(( w - f ))
  if   [ "$p" -lt 60 ]; then col=46
  elif [ "$p" -lt 85 ]; then col=220
  else col=196; fi
  c $col; for ((i=0;i<f;i++)); do printf '█'; done
  c 238;  for ((i=0;i<e;i++)); do printf '░'; done
  rs
}
mx_row() { # label color value  [pct]
  local lab="$1" col="$2" val="$3" pct="$4"
  c $LB; printf '  %-8s' "$lab"; c $DM; printf '│ '
  c "$col"; B; printf '%-22s' "$val"; rs
  if [ -n "$pct" ]; then printf ' '; mx_bar "$pct" 12; c 250; printf ' %3s%%' "$pct"; rs; fi
  printf '\n'
}

mx_battery() {
  local j p s
  if command -v termux-battery-status >/dev/null; then
    j=$(timeout 2 termux-battery-status 2>/dev/null)
    p=$(printf '%s' "$j" | sed -n 's/.*"percentage": *\([0-9]*\).*/\1/p')
    s=$(printf '%s' "$j" | sed -n 's/.*"status": *"\([A-Z_]*\)".*/\1/p')
  fi
  if [ -z "$p" ] && [ -r /sys/class/power_supply/battery/capacity ]; then
    p=$(cat /sys/class/power_supply/battery/capacity)
    s=$(cat /sys/class/power_supply/battery/status 2>/dev/null)
  fi
  BAT_P="$p"; BAT_S="$s"
}

mx_info() {
  local up mem_t mem_a mem_u mem_p st_p st_u st_t ip kernel model
  model=$(getprop ro.product.model 2>/dev/null); [ -z "$model" ] && model="Android"
  local ver; ver=$(getprop ro.build.version.release 2>/dev/null)
  if [ -r /proc/meminfo ]; then
    mem_t=$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo)
    mem_a=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)
    mem_u=$((mem_t-mem_a)); mem_p=$((mem_u*100/mem_t))
  fi
  read -r st_t st_u st_p <<<"$(df -k "$HOME" 2>/dev/null | awk 'NR==2{printf "%d %d %d", $2/1048576, $3/1048576, $5+0}')"
  if [ -r /proc/uptime ]; then
    up=$(awk '{d=int($1/86400);h=int(($1%86400)/3600);m=int(($1%3600)/60); if(d>0)printf "%dd %dh %dm",d,h,m; else printf "%dh %dm",h,m}' /proc/uptime)
  else up=$(uptime -p 2>/dev/null | sed 's/up //'); fi
  ip=$(ip -4 route get 1.1.1.1 2>/dev/null | sed -n 's/.* src \([0-9.]*\).*/\1/p')
  [ -z "$ip" ] && ip=$(ifconfig 2>/dev/null | awk '/inet /&&$2!="127.0.0.1"{print $2;exit}')
  [ -z "$ip" ] && ip="offline"
  mx_battery
  local bat="n/a"; [ -n "$BAT_P" ] && bat="${BAT_P}% ${BAT_S}"

  printf '\n'
  mx_row "USER"   46  "$(whoami)@termux"
  mx_row "DEVICE" 45  "$model · Android $ver"
  mx_row "TIME"   220 "$(date '+%a %d %b %Y  %H:%M')"
  mx_row "UPTIME" 213 "${up:-n/a}"
  [ -n "$BAT_P" ] && mx_row "BATTERY" 154 "$bat" "$BAT_P"
  [ -n "$mem_p" ] && mx_row "RAM"     81  "${mem_u}M / ${mem_t}M" "$mem_p"
  [ -n "$st_p" ]  && mx_row "STORAGE" 208 "${st_u}G / ${st_t}G" "$st_p"
  mx_row "IP"     51  "$ip"
  if [ "$SECURITY" = "1" ]; then
    local tsip adb frida
    tsip=$(ip -4 addr 2>/dev/null | awk '/inet 100\./{sub(/\/.*/,"",$2);print $2;exit}')
    [ -n "$tsip" ] && mx_row "VPN" 141 "Tailscale $tsip" || mx_row "VPN" 240 "none"
    command -v adb >/dev/null && mx_row "ADB" 177 "$(adb version 2>/dev/null | awk 'NR==1{print $5}')" || true
    command -v frida >/dev/null && mx_row "FRIDA" 203 "$(frida --version 2>/dev/null)" || true
  fi
}

# ---------- matrix rain ----------
mx_rain() {
  [ "$RAIN" = "1" ] || return
  local rows=14 i
  tput civis 2>/dev/null
  for ((i=0;i<rows;i++)); do
    awk -v w="$COLS" -v s="$RANDOM$i" 'BEGIN{srand(s); n=split("0 1 0 1 ﾊ ﾐ ﾋ ｳ ｼ ﾅ ﾓ ﾆ ｻ ﾜ ﾂ ｱ ｲ ｴ ｵ ｶ ｷ ｹ ｺ ｽ ﾈ ﾎ",ch," ");
      for(x=0;x<w;x++){ r=rand();
        if(r<0.12){ printf "\033[1;38;5;231m%s\033[0m", ch[int(rand()*n)+1] }
        else if(r<0.35){ printf "\033[38;5;46m%s\033[0m", ch[int(rand()*n)+1] }
        else if(r<0.5){ printf "\033[38;5;28m%s\033[0m", ch[int(rand()*n)+1] }
        else printf " " }
      printf "\n"}'
    sleep 0.035
  done
  tput cnorm 2>/dev/null
  clear
}

# ---------- banner ----------
mx_banner() {
  COLS=$(tput cols 2>/dev/null || echo 60)
  [ "$1" != "noclear" ] && clear
  local line n=0 w=0 top bot
  mapfile -t LOGO < <(mx_logo)
  for line in "${LOGO[@]}"; do [ ${#line} -gt $w ] && w=${#line}; done
  [ $w -gt $((COLS-2)) ] && w=$((COLS-2))
  printf '\n'
  for line in "${LOGO[@]}"; do
    c "${G[$((n % ${#G[@]}))]}"; B; printf ' %s\n' "${line:0:$((COLS-2))}"; rs; n=$((n+1))
  done
  # divider with gradient
  printf ' '
  local i; for ((i=0;i<w;i++)); do c "${G[$(( i*${#G[@]}/ (w>0?w:1) ))]}"; printf '━'; done; rs; printf '\n'
  c $DM; printf '  ░ secure shell · %s ░\n' "$(date +%H:%M)"; rs
  [ "$PANEL" = "1" ] && mx_info
  printf '\n'
}

# ---------- prompt ----------
mx_git() { local b; b=$(git symbolic-ref --short HEAD 2>/dev/null) && printf ' \001\033[38;5;220m\002 %s\001\033[0m\002' "$b"; }
mx_ps1() {
  local ec=$?
  local st
  if [ $ec -eq 0 ]; then st="\[\033[38;5;46m\]✔"; else st="\[\033[38;5;196m\]✘ $ec"; fi
  PS1="\n\[\033[38;5;${AC}m\]┌──[\[\033[1;38;5;${AC}m\]${NAME}\[\033[0;38;5;${AC}m\]]─[\[\033[38;5;45m\]\w\[\033[38;5;${AC}m\]]\$(mx_git) ${st}\n\[\033[38;5;${AC}m\]└──╼ \[\033[1;38;5;${AC}m\]❯\[\033[0m\] "
}
PROMPT_COMMAND=mx_ps1

# ---------- user commands ----------
mx_save() { cat > "$MXDIR/config" <<CFG
NAME="$NAME"
THEME="$THEME"
FONT="$FONT"
RAIN="$RAIN"
PANEL="$PANEL"
SECURITY="$SECURITY"
CFG
}
mxname()  { [ -z "$1" ] && { echo "usage: mxname TEXT"; return; }; NAME="$*"; mx_save; mx_banner; }
mxtheme() { case "$1" in green|red|blue|purple|gold) THEME="$1"; mx_theme_load; mx_save; mx_banner;; *) echo "themes: green red blue purple gold";; esac; }
mxfont()  { [ -z "$1" ] && { echo "fonts: matrix big slant standard small shadow block banner script"; return; }; FONT="$1"; mx_save; mx_banner; }
mxrain()  { RAIN=1; mx_rain; mx_banner; }
mxrainoff() { RAIN=0; mx_save; echo "rain off"; }
mxrainon()  { RAIN=1; mx_save; echo "rain on"; }
mxpanel() { PANEL="${1:-1}"; mx_save; mx_banner; }
mxhelp() {
  c $AC; B; echo " MATRIX commands"; rs
  c 250; printf '  mxname TEXT     change header text\n  mxtheme NAME    green red blue purple gold\n  mxfont NAME     matrix big slant standard small shadow block banner script\n  mxrain          replay intro   (mxrainon / mxrainoff)\n  mxpanel 0|1     hide or show system panel\n  mxhelp          this list\n'; rs
}
alias ll='ls -lah --color=auto' ls='ls --color=auto' ..='cd ..' cls='clear'

# ---------- run on new interactive shell ----------
if [ -z "$MX_SHOWN" ] && [ -t 1 ]; then
  export MX_SHOWN=1
  COLS=$(tput cols 2>/dev/null || echo 60)
  mx_rain
  mx_banner noclear
fi
EOF

touch "$HOME/.hushlogin"
sed -i '/# >>> MATRIX HEADER >>>/,/# <<< MATRIX HEADER <<</d' "$RC" 2>/dev/null || true
cat >> "$RC" <<'EOF'
# >>> MATRIX HEADER >>>
[ -f "$HOME/.matrix/matrix.sh" ] && . "$HOME/.matrix/matrix.sh"
# <<< MATRIX HEADER <<<
EOF
echo "[MATRIX] done. Close Termux and open it again (or run: exec bash)"
