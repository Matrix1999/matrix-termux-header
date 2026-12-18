#!/data/data/com.termux/files/usr/bin/bash
# MATRIX HEADER v1.1 - custom Termux header (pure bash, no oh-my-zsh)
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
  c $AC; B; echo " MATRIX commands  (full portal: mx)"; rs
  c 250; printf '  mxname TEXT     change header text\n  mxtheme NAME    green red blue purple gold\n  mxfont NAME     matrix big slant standard small shadow block banner script\n  mxrain          replay intro   (mxrainon / mxrainoff)\n  mxpanel 0|1     hide or show system panel\n  mxhelp          this list\n'; rs
}
alias ll='ls -lah --color=auto' ls='ls --color=auto' ..='cd ..' cls='clear'

[ -f "$MXDIR/portal.sh" ] && . "$MXDIR/portal.sh"

# ---------- run on new interactive shell ----------
if [ -z "$MX_SHOWN" ] && [ -t 1 ]; then
  export MX_SHOWN=1
  COLS=$(tput cols 2>/dev/null || echo 60)
  mx_rain
  mx_banner noclear
fi
EOF

cat > "$D/portal.sh" <<'PORTAL_EOF'
# ============================================================
#  MATRIX PORTAL  -  interactive control center  (type: mx)
# ============================================================
MX_VER="1.1"
MX_REPO="Matrix1999/matrix-termux-header"

mx_emblem() {
  local i=0 line
  while IFS= read -r line; do
    c "${G[$((i % ${#G[@]}))]}"; B; printf '        %s\n' "$line"; rs; i=$((i+1))
  done <<'E'
     ▄▄▄████████▄▄▄
   ▄██▀▀▀      ▀▀▀██▄
  ██▀  ██▄      ▄██  ▀██
  ██   ██ ▀█▄▄█▀ ██   ██
  ██   ██   ▀▀   ██   ██
   ██▄ ▀▀        ▀▀ ▄██
    ▀██▄▄        ▄▄██▀
       ▀▀██▄▄▄▄██▀▀
          ▀▀██▀▀
E
}

mx_rule() { # width
  local w=${1:-50} i n=${#G[@]}
  printf ' '; for ((i=0;i<w;i++)); do c "${G[$((i*n/w))]}"; printf '━'; done; rs; printf '\n'
}

mx_head() {
  clear; COLS=$(tput cols 2>/dev/null || echo 60)
  local w=$((COLS-2)); [ $w -gt 52 ] && w=52
  printf '\n'; mx_emblem; printf '\n'
  c $AC; B; printf '   ◢◤ M A T R I X   P O R T A L ◥◣'; rs; c $DM; printf '  v%s\n' "$MX_VER"; rs
  mx_rule $w
  local r p s
  [ "$RAIN" = 1 ] && r="on" || r="off"; [ "$PANEL" = 1 ] && p="on" || p="off"; [ "$SECURITY" = 1 ] && s="on" || s="off"
  c $LB; printf '  name '; c $AC; B; printf '%s' "$NAME"; rs
  c $DM; printf ' │ '; c $LB; printf 'theme '; c $AC; printf '%s' "$THEME"
  c $DM; printf ' │ '; c $LB; printf 'rain '; c $AC; printf '%s' "$r"
  c $DM; printf ' │ '; c $LB; printf 'panel '; c $AC; printf '%s\n' "$p"; rs
  mx_rule $w; printf '\n'
}

mx_title() { c $AC; B; printf '  ▌ %s\n' "$1"; rs; printf '\n'; }
mx_wait()  { printf '\n'; c $DM; printf '  press any key to continue...'; rs; read -rsn1 _; }
mx_flash() { printf '\n'; c 46; B; printf '  ✔ %s\n' "$1"; rs; sleep 0.9; }
mx_warn()  { printf '\n'; c 203; B; printf '  ✘ %s\n' "$1"; rs; sleep 1.1; }

# items in MX_ITEMS as "label|description" ; result in MX_SEL (-1 = back)
mx_pick() {
  local n=${#MX_ITEMS[@]} sel=${MX_START:-0} k r i lab des
  tput civis 2>/dev/null
  while :; do
    for ((i=0;i<n;i++)); do
      lab="${MX_ITEMS[$i]%%|*}"; des="${MX_ITEMS[$i]#*|}"
      if [ $i -eq $sel ]; then
        c $AC; B; printf '  ❯ '; printf '%b' "$lab"; rs
      else
        c 250; printf '    '; printf '%b' "$lab"; rs
      fi
      printf '\033[K\n'
    done
    printf '\033[K\n'; c $DM; printf '  %s' "${MX_ITEMS[$sel]#*|}"; rs; printf '\033[K\n'
    printf '\033[K\n'; c 238; printf '  ↑↓ move   enter select   q back'; rs; printf '\033[K'
    IFS= read -rsn1 k || { MX_SEL=-1; break; }
    if [ "$k" = $'\e' ]; then
      read -rsn2 -t 0.05 r
      case "$r" in
        '[A') sel=$(( (sel-1+n) % n )) ;;
        '[B') sel=$(( (sel+1) % n )) ;;
        '') MX_SEL=-1; break ;;
      esac
    else
      case "$k" in
        k) sel=$(( (sel-1+n) % n )) ;;
        j) sel=$(( (sel+1) % n )) ;;
        q|Q) MX_SEL=-1; break ;;
        '') MX_SEL=$sel; break ;;
        [0-9]) if [ "$k" -ge 1 ] && [ "$k" -le "$n" ]; then MX_SEL=$((k-1)); break; fi
               if [ "$k" -eq 0 ]; then MX_SEL=-1; break; fi ;;
      esac
    fi
    printf '\033[%dA\r' $((n+3))
  done
  printf '\n'; tput cnorm 2>/dev/null
}

mx_swatch() { # theme name -> colored blocks
  local P
  case "$1" in
    red)    P=(52 88 124 160 196 203) ;;
    blue)   P=(17 18 24 33 39 51) ;;
    purple) P=(53 54 91 129 165 207) ;;
    gold)   P=(94 130 172 208 214 220) ;;
    *)      P=(22 28 34 40 46 118) ;;
  esac
  local x; for x in "${P[@]}"; do printf '\033[38;5;%sm██' "$x"; done; rs
}

mx_ask() { # prompt default -> REPLY
  tput cnorm 2>/dev/null
  c $LB; printf '  %s ' "$1"; c $DM; printf '[%s]' "$2"; c $AC; printf ' ❯ '; rs
  read -r REPLY; [ -z "$REPLY" ] && REPLY="$2"
}

# ---------------- screens ----------------
mx_s_name() {
  mx_head; mx_title "Header name"
  c 250; printf '  Text shown in the logo and prompt (max 18 chars).\n\n'; rs
  mx_ask "New name" "$NAME"
  local v="${REPLY:0:18}"
  if [ -z "$v" ]; then mx_warn "Empty name ignored"; return; fi
  NAME="$v"; mx_save; mx_banner; mx_wait
}

mx_s_theme() {
  while :; do
    mx_head; mx_title "Color theme"
    MX_ITEMS=(
      "$(mx_swatch green)  Green|Classic matrix green"
      "$(mx_swatch red)  Red|Cyber red, high alert"
      "$(mx_swatch blue)  Blue|Ice blue, calm and clean"
      "$(mx_swatch purple)  Purple|Neon purple"
      "$(mx_swatch gold)  Gold|Warm gold, premium look"
    )
    MX_START=0; mx_pick
    [ $MX_SEL -lt 0 ] && return
    case $MX_SEL in 0) THEME=green;; 1) THEME=red;; 2) THEME=blue;; 3) THEME=purple;; 4) THEME=gold;; esac
    mx_theme_load; mx_save; mx_flash "Theme set to $THEME"
  done
}

mx_s_font() {
  mx_head; mx_title "Logo font"
  c 250; printf '  Fonts apply to custom names. MATRIX uses the built-in block logo.\n\n'; rs
  MX_ITEMS=("matrix|Built-in block logo (default)" "big|Big, readable" "slant|Slanted" "standard|Classic figlet" "small|Compact" "shadow|Shadow outline" "block|Heavy blocks" "banner|Banner style" "script|Script lettering")
  MX_START=0; mx_pick
  [ $MX_SEL -lt 0 ] && return
  FONT="${MX_ITEMS[$MX_SEL]%%|*}"; mx_save; mx_banner; mx_wait
}

mx_toggle() { # var label
  local v; eval "v=\$$1"
  if [ "$v" = 1 ]; then eval "$1=0"; else eval "$1=1"; fi
  mx_save
}

mx_s_startup() {
  local st=0
  while :; do
    mx_head; mx_title "Startup options"
    local r p s
    [ "$RAIN" = 1 ] && r="\033[38;5;46mON \033[0m" || r="\033[38;5;203mOFF\033[0m"
    [ "$PANEL" = 1 ] && p="\033[38;5;46mON \033[0m" || p="\033[38;5;203mOFF\033[0m"
    [ "$SECURITY" = 1 ] && s="\033[38;5;46mON \033[0m" || s="\033[38;5;203mOFF\033[0m"
    MX_ITEMS=("Matrix rain intro     $r|Falling code animation when Termux opens"
              "System info panel     $p|Battery, RAM, storage, IP and more"
              "Security row          $s|Tailscale, ADB and Frida status")
    MX_START=$st; mx_pick
    [ $MX_SEL -lt 0 ] && return
    st=$MX_SEL
    case $MX_SEL in 0) mx_toggle RAIN;; 1) mx_toggle PANEL;; 2) mx_toggle SECURITY;; esac
  done
}

mx_s_tools() {
  while :; do
    mx_head; mx_title "Tools"
    MX_ITEMS=("Replay intro|Run the rain animation and banner now"
              "Preview banner|Show the current header"
              "Backup settings|Save a copy of your config"
              "Restore settings|Load the last backup"
              "Reset to defaults|Name MATRIX, green theme, everything on")
    MX_START=0; mx_pick
    case $MX_SEL in
      -1) return ;;
      0) clear; COLS=$(tput cols); mx_rain; mx_banner; mx_wait ;;
      1) mx_banner; mx_wait ;;
      2) cp "$MXDIR/config" "$MXDIR/config.bak"; mx_flash "Backup saved" ;;
      3) if [ -f "$MXDIR/config.bak" ]; then cp "$MXDIR/config.bak" "$MXDIR/config"; . "$MXDIR/config"; mx_theme_load; mx_flash "Settings restored"; else mx_warn "No backup found"; fi ;;
      4) mx_ask "Reset everything? type yes" "no"
         if [ "$REPLY" = yes ]; then NAME=MATRIX; THEME=green; FONT=matrix; RAIN=1; PANEL=1; SECURITY=1; mx_theme_load; mx_save; mx_flash "Defaults restored"; else mx_warn "Cancelled"; fi ;;
    esac
  done
}

mx_s_sys() { mx_head; mx_title "System information"; mx_info; mx_wait; }

mx_s_update() {
  mx_head; mx_title "Update"
  c 250; printf '  Fetching latest version from GitHub...\n'; rs
  if curl -fsSL "https://raw.githubusercontent.com/$MX_REPO/main/matrix-install.sh" -o "$MXDIR/.upd.sh"; then
    bash "$MXDIR/.upd.sh" >/dev/null 2>&1; rm -f "$MXDIR/.upd.sh"
    mx_flash "Updated. Restarting shell..."; exec bash
  else
    rm -f "$MXDIR/.upd.sh"; mx_warn "Could not reach GitHub"
  fi
}

mx_s_about() {
  mx_head; mx_title "About"
  c 250; printf '  MATRIX Header  v%s\n' "$MX_VER"
  printf '  Pure bash header, prompt and control portal for Termux.\n\n'
  c $LB; printf '  repo     '; c $AC; printf 'github.com/%s\n' "$MX_REPO"
  c $LB; printf '  config   '; c $AC; printf '%s\n' "$MXDIR/config"
  c $LB; printf '  shell    '; c $AC; printf 'bash %s\n' "${BASH_VERSION%%(*}"; rs
  mx_wait
}

mx_s_help() {
  mx_head; mx_title "Commands"
  c $AC; printf '  mx  mhelp  matrix'; c 250; printf '   open this portal\n'
  c $AC; printf '  mxname TEXT       '; c 250; printf '   change header text\n'
  c $AC; printf '  mxtheme NAME      '; c 250; printf '   green red blue purple gold\n'
  c $AC; printf '  mxfont NAME       '; c 250; printf '   change logo font\n'
  c $AC; printf '  mxrain            '; c 250; printf '   replay intro\n'
  c $AC; printf '  mxpanel 0|1       '; c 250; printf '   hide or show panel\n'; rs
  mx_wait
}

mx_s_uninstall() {
  mx_head; mx_title "Uninstall"
  c 203; B; printf '  This removes MATRIX Header from Termux.\n'; rs
  c 250; printf '  Your shell goes back to the default look.\n\n'; rs
  mx_ask "Type UNINSTALL to confirm" "cancel"
  if [ "$REPLY" = "UNINSTALL" ]; then
    rm -f "$HOME/.hushlogin"
    sed -i '/# >>> MATRIX HEADER >>>/,/# <<< MATRIX HEADER <<</d' "$HOME/.bashrc" 2>/dev/null
    rm -rf "$MXDIR"
    clear; c 46; B; printf '\n  ✔ MATRIX Header removed. Goodbye.\n\n'; rs; sleep 1; exec bash
  else mx_warn "Cancelled"; fi
}

mx_portal() {
  [ -t 0 ] || { echo "run mx in a terminal"; return; }
  while :; do
    mx_head
    MX_ITEMS=(
      "Appearance|Change name, color theme and logo font"
      "Startup|Rain intro, info panel and security row"
      "Tools|Replay, preview, backup, restore, reset"
      "System info|Live device, memory, storage and network"
      "Commands|Quick reference for all mx commands"
      "Update|Fetch the latest version from GitHub"
      "About|Version and repository"
      "Uninstall|Remove MATRIX Header from Termux"
      "Exit|Close the portal")
    MX_START=${MX_LAST:-0}; mx_pick
    [ $MX_SEL -lt 0 ] && break
    MX_LAST=$MX_SEL
    case $MX_SEL in
      0) mx_s_appear ;; 1) mx_s_startup ;; 2) mx_s_tools ;; 3) mx_s_sys ;;
      4) mx_s_help ;; 5) mx_s_update ;; 6) mx_s_about ;; 7) mx_s_uninstall ;; 8) break ;;
    esac
  done
  tput cnorm 2>/dev/null; clear; mx_banner noclear
}

mx_s_appear() {
  while :; do
    mx_head; mx_title "Appearance"
    MX_ITEMS=("Header name|Currently: $NAME" "Color theme|Currently: $THEME" "Logo font|Currently: $FONT")
    MX_START=0; mx_pick
    case $MX_SEL in -1) return;; 0) mx_s_name;; 1) mx_s_theme;; 2) mx_s_font;; esac
  done
}

mx()     { mx_portal; }
mhelp()  { mx_portal; }
matrix() { mx_portal; }
PORTAL_EOF

touch "$HOME/.hushlogin"
sed -i '/# >>> MATRIX HEADER >>>/,/# <<< MATRIX HEADER <<</d' "$RC" 2>/dev/null || true
cat >> "$RC" <<'EOF'
# >>> MATRIX HEADER >>>
[ -f "$HOME/.matrix/matrix.sh" ] && . "$HOME/.matrix/matrix.sh"
# <<< MATRIX HEADER <<<
EOF
echo "[MATRIX] done. Close Termux and open it again (or run: exec bash)"
