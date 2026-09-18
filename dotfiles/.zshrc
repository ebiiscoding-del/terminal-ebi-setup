# ---- Auto-record session (enables cplast: copy last command's output on demand) ----
# NOTE: if this ever causes display/typing glitches, comment out this whole
# block (down to and including "fi") to fully disable it -- everything else
# in this file works fine without it.
#
# IMPORTANT: only activate for a genuine interactive terminal session (stdin
# is a real tty). Apps like Zed/VS Code spawn a background shell just to
# capture PATH/env vars, reading its output via a pipe -- without this guard,
# that spawned shell gets hijacked into `script`'s interactive recording
# session and never exits, hanging whatever was waiting to read its output.
if [ -z "$IN_SCRIPT_RECORDING" ] && [ -t 0 ]; then
    export IN_SCRIPT_RECORDING=1
    exec script -q ~/.session_transcript.log
fi

# The script wrapper above can cause zsh to lose track of the real terminal
# width (falls back to a stale/default COLUMNS). Re-check it directly before
# every prompt so RPROMPT positioning and line-redraw stay accurate.
_resync_terminal_size() {
  local sz=($(stty size 2>/dev/null))
  if [ -n "$sz[1]" ]; then
    LINES=$sz[1]
    COLUMNS=$sz[2]
  fi
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _resync_terminal_size

figlet -f univers "TH3ERV" | while IFS= read -r line; do
  padding=$(( (COLUMNS - ${#line}) / 2 ))
  printf "%${padding}s%s\n" "" "$line"
done | lolcat --freq 0.2 --seed 40
fastfetch

_greetings=(
  "Terminal's warmed up. Let's break something beautiful."
  "Welcome back, chaos engineer."
  "Another day, another commit message you'll regret."
  "Systems nominal. Mistakes pending."
  "You. Me. This shell. Let's cause some bugs."
  "Booting sarcasm module... done."
  "Coffee not included. Bugs are free though."
  "Loading motivation... 404 not found."
)
_greeting_colors=(39 141 212 114 226 208 87 183 209 75)
_g="${_greetings[$((RANDOM % ${#_greetings[@]} + 1))]}"
_gc="${_greeting_colors[$((RANDOM % ${#_greeting_colors[@]} + 1))]}"
echo -e "\033[38;5;${_gc}m${_g}\033[0m"
echo ""

typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

#source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
#[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

#env secrets
[ -f ~/.env.secrets ] && source ~/.env.secrets


# history setup
HISTFILE=$HOME/.zhistory
SAVEHIST=1000
HISTSIZE=999
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify

# completion using arrow keys (based on history)
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

ZSH_AUTOSUGGEST_USE_ASYNC=0
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ---- Eza (better ls) -----
function ls() {
  script -q /dev/null eza -1 --icons --color=always --group-directories-first "$@" | python3 ~/.coloreza.py
}

# ---- Eza tree view (opt-in, for when you actually want the recursive view) ----
function lt() {
  script -q /dev/null eza -TL 5 --icons --color=always --group-directories-first --ignore-glob="node_modules|.git|__pycache__|dist|build|.venv|*.egg-info|Library|Group Containers|Containers" "$@" | python3 ~/.coloreza.py
}

# ---- Strip ANSI codes so clipboard content is clean, plain text ----
_strip_ansi() {
  python3 ~/.strip_ansi.py
}

# ---- cc: run a command, show it normally, AND copy its clean output to clipboard ----
# Usage: cc ls -la ~/Downloads
cc() {
  "$@" 2>&1 | tee /dev/tty | _strip_ansi | pbcopy
}

# ---- cplast: copy the last N commands' output to clipboard, decided after the fact ----
# Usage: cplast       -> copies just the last command's output
#        cplast 3     -> copies the last 3 commands' output (with context)
cplast() {
  local N="${1:-1}"
  if ! [[ "$N" =~ ^[0-9]+$ ]] || [ "$N" -lt 1 ]; then
    echo "Usage: cplast [N]  (N must be a positive number, default 1)"
    return 1
  fi
  local log="$HOME/.session_transcript.log"
  if [ ! -f "$log" ]; then
    echo "No session transcript found."
    return 1
  fi
  local -a prompt_lines
  prompt_lines=($(grep -n "╭─" "$log" | cut -d: -f1))
  local n=${#prompt_lines[@]}
  if [ "$N" -ge "$n" ]; then
    echo "Not enough command history yet (only $((n-1)) command(s) available)."
    return 1
  fi
  local start=$((prompt_lines[n-N] + 2))
  local end=$((prompt_lines[n] - 1))
  if [ "$end" -lt "$start" ]; then
    echo "No output to copy."
    return 1
  fi
  sed -n "${start},${end}p" "$log" | _strip_ansi | pbcopy
  if [ "$N" -eq 1 ]; then
    echo "✔ Copied last command's output to clipboard."
  else
    echo "✔ Copied last $N commands' output to clipboard."
  fi
}

# ---- Zoxide (better cd) ----
eval "$(zoxide init zsh)"
alias cd="z"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

export PATH="$HOME/.nvm/versions/node/v22.16.0/lib/node_modules/@webos-tools/cli/bin:$PATH"
export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
export PATH="$HOME/.local/bin:$PATH"

(( ! ${+functions[p10k]} )) || p10k finalize

# ── fzf ──
eval "$(fzf --zsh)"

# ── bat (better cat) ──
alias cat="bat"
alias bat="bat --theme=Dracula"

# ── lazygit ──
alias lg="lazygit"

# ── tldr ──
alias help="tldr"

# Show repo info when entering a git project
function cd() {
  z "$@" && if git rev-parse --git-dir > /dev/null 2>&1; then
    onefetch
  fi
}

# ── eza colors ──
export EZA_COLORS="\
di=38;5;141:\
ln=38;5;212:\
ex=38;5;84:\
fi=2:\
*.js=38;5;220:\
*.ts=38;5;39:\
*.json=38;5;196:\
*.md=38;5;117:\
*.html=38;5;208:\
*.css=38;5;171:\
*.env=38;5;196:\
*.sh=38;5;114:\
*.png=38;5;213:\
*.jpg=38;5;213:\
*.svg=38;5;213:\
*.zip=38;5;227:\
*.gitignore=38;5;242:"

# ── GitHub Copilot CLI ──
alias '??'='gh copilot -p'
alias 'git?'='gh copilot -p "git command to"'

# ── httpie ──
alias api="http"

# ── Game Mode ──
function gameon() {
  echo "🎮 Starting Steam..."
  open -a Steam
  echo "✔ Steam launched! Have fun!"
}

function gameoff() {
  echo "🎮 Shutting down game mode..."
  launchctl remove com.valvesoftware.steam.ipctool 2>/dev/null
  pkill -9 -f "Steam.AppBundle" 2>/dev/null
  pkill -9 -f "ipcserver" 2>/dev/null
  pkill -9 -f "wine" 2>/dev/null
  pkill -9 -f "winedevice" 2>/dev/null
  echo "✔ Steam and Wine killed! Your Mac is free!"
  uptime
}

# ── Pomodoro ──
alias pomo='bash ~/.pomodoro.sh'
alias pomobreak='bash ~/.pomodoro.sh break'

# ── Dev Environment ──
alias devstart='bash ~/.devstart.sh'
alias devstop='bash ~/.devstop.sh'

# ── Git Helper ──
alias gw='bash ~/.git_helper.sh'

# ── List Applications ──
alias apps="eza -TL 1 /Applications"

# ── Custom colored path prompt ──
source ~/.custom_prompt.zsh

# ── Dashboard ──
alias dash='bash ~/.dashboard.sh'

# -- Ollama --
alias ollamastart='bash ~/.ollama_start.sh'
alias ollamastop='pkill ollama'

# -- Tandem --
alias killtandem='kill -9 $(lsof -ti :1420) 2>/dev/null; kill -9 $(lsof -ti :1421) 2>/dev/null'
alias tandemclean='kill -9 $(lsof -tiTCP:1420) 2>/dev/null; kill -9 $(lsof -tiTCP:1421) 2>/dev/null; pkill -f vite 2>/dev/null'
alias tandemclean='kill -9 $(lsof -tiTCP:1420) 2>/dev/null; kill -9 $(lsof -tiTCP:1421) 2>/dev/null; pkill -f vite 2>/dev/null; pkill -f "cargo  run" 2>/dev/null; pkill -f "cargo run" 2>/dev/null; pkill -f "target/debug/tandem" 2>/dev/null; pkill -f "caffeinate -i" 2>/dev/null; pkill -f "caffeinate -i -w" 2>/dev/null'

# -- Ranger --
alias ranger='ranger --choosedir=$HOME/.rangerdir; cd "$(cat $HOME/.rangerdir)"'


# ------------------------------------------------------------------------------------------------------------------------


# ThoughtForge — extract blueprint-drop.zip and deploy to project
thoughtforge-deploy() {
  local BASE=~/Documents/Ebi-Workspace/craftlane/web-apps/thoughtforge
  local DL=~/Downloads
  local ZIP="$DL/blueprint-drop.zip"
  local EXTRACT_DIR="$DL/blueprint-drop"

  local -A FILES=(
    # Service TASK files
    document-service-TASK.md   services/document-service/TASK.md
    character-service-TASK.md  services/character-service/TASK.md
    project-service-TASK.md    services/project-service/TASK.md
    agent-service-TASK.md      services/agent-service/TASK.md
    search-service-TASK.md     services/search-service/TASK.md
    assistant-service-TASK.md  services/assistant-service/TASK.md
    frontend-TASK.md           frontend/TASK.md
    flutter-app-TASK.md        flutter-app/TASK.md
    # Root-level docs
    BLUEPRINT_LOG.md           BLUEPRINT_LOG.md
    AGENTS.md                  AGENTS.md
    CLAUDE.md                  CLAUDE.md
    AI_WORKFLOW.md             AI_WORKFLOW.md
    AI_INDEX.md                AI_INDEX.md
    AI_INDEX_PATCH.md          AI_INDEX_PATCH.md
    SECURITY_REPORT.md         SECURITY_REPORT.md
    README.md                  README.md
  )

  local PURPLE='\033[0;35m'
  local CYAN='\033[0;36m'
  local GREEN='\033[0;32m'
  local YELLOW='\033[0;33m'
  local RED='\033[0;31m'
  local DIM='\033[2m'
  local BOLD='\033[1m'
  local RESET='\033[0m'

  _div()  { printf "  ${DIM}────────────────────────────────────────${RESET}\n"; }
  _hdiv() { printf "  ${DIM}════════════════════════════════════════${RESET}\n"; }

  # Inline spinner — runs command directly, no background job, no zsh noise
  _spin() {
    local msg="$1"; shift
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local i=0
    "$@" &
    local pid=$!
    while kill -0 $pid 2>/dev/null; do
      printf "\r  ${CYAN}${frames[$((i % 10))]}${RESET}  ${DIM}${msg}${RESET}"
      ((i++))
      sleep 0.08
    done
    wait $pid 2>/dev/null
    printf "\r\033[K"
  }

  [[ -n "$1" ]] && ZIP="$1"

  echo ""
  _hdiv
  printf "  ${BOLD}${PURPLE}🏗  Mr. Blueprint's Deploy Pipeline${RESET}\n"
  _hdiv
  echo ""

  # Extract
  if [[ -f "$ZIP" ]]; then
    _spin "Unrolling blueprints..." unzip -o "$ZIP" -d "$EXTRACT_DIR" > /dev/null 2>&1
    printf "  ${GREEN}▸${RESET}  Blueprints unrolled\n"
  else
    printf "  ${YELLOW}▸${RESET}  No zip — checking Downloads for loose files\n"
    EXTRACT_DIR="$DL"
  fi

  # Deliver
  echo ""
  _div
  printf "  ${BOLD}${CYAN}📬  Delivering to the crew${RESET}\n"
  _div
  echo ""

  local moved=0 skipped=0
  local -a staged=()

  for src dest in ${(kv)FILES}; do
    if [[ -f "$EXTRACT_DIR/$src" ]]; then
      # Ensure destination directory exists (handles new dirs like flutter-app/)
      mkdir -p "$BASE/$(dirname "$dest")" 2>/dev/null
      cp "$EXTRACT_DIR/$src" "$BASE/$dest" 2>/dev/null
      if [[ $? -eq 0 ]]; then
        printf "  ${GREEN}✦${RESET}  ${BOLD}%-36s${RESET}  ${DIM}→ %s${RESET}\n" "$src" "$dest"
        staged+=("$dest")
        ((moved++))
        rm -f "$EXTRACT_DIR/$src" 2>/dev/null
      else
        printf "  ${RED}✗${RESET}  ${BOLD}%-36s${RESET}  ${RED}copy failed${RESET}\n" "$src"
      fi
    else
      printf "  ${DIM}◌  %-36s not in the bag${RESET}\n" "$src"
      ((skipped++))
    fi
  done

  echo ""
  _div
  printf "  ${GREEN}✦ %d delivered${RESET}   ${DIM}◌ %d skipped${RESET}\n" $moved $skipped
  _div
  echo ""

  # Cleanup
  printf "  ${BOLD}${PURPLE}🧹  Shredding the evidence${RESET}\n"
  echo ""

  local cleaned=0
  if [[ -d "$EXTRACT_DIR" && "$EXTRACT_DIR" != "$DL" ]]; then
    rm -rf "$EXTRACT_DIR" 2>/dev/null
    printf "  ${GREEN}✦${RESET}  ${DIM}Extracted folder — gone${RESET}\n"
    ((cleaned++))
  fi
  if [[ -f "$ZIP" ]]; then
    rm -f "$ZIP" 2>/dev/null
    printf "  ${GREEN}✦${RESET}  ${DIM}blueprint-drop.zip — gone${RESET}\n"
    ((cleaned++))
  fi
  for src in ${(k)FILES}; do
    if [[ -f "$DL/$src" ]]; then
      rm -f "$DL/$src" 2>/dev/null
      printf "  ${GREEN}✦${RESET}  ${DIM}${src} — gone${RESET}\n"
      ((cleaned++))
    fi
  done
  [[ $cleaned -eq 0 ]] && printf "  ${DIM}◌  Nothing to clean${RESET}\n"

  # Git push
  if [[ ${#staged[@]} -gt 0 ]]; then
    echo ""
    _div
    printf "  ${BOLD}${CYAN}🚀  Sending to the repo${RESET}\n"
    _div
    echo ""

    _spin "Staging..." git -C "$BASE" add "${staged[@]}" > /dev/null 2>&1
    printf "  ${GREEN}✦${RESET}  ${DIM}Staged${RESET}\n"

    _spin "Committing..." git -C "$BASE" commit -m "🤖 Mr. Blueprint dropped the blueprints. The crew has their orders." > /dev/null 2>&1
    printf "  ${GREEN}✦${RESET}  ${DIM}Committed${RESET}\n"

    _spin "Pushing to main..." git -C "$BASE" push origin main > /dev/null 2>&1
    local push_status=$?

    if [[ $push_status -eq 0 ]]; then
      printf "  ${GREEN}✦${RESET}  ${DIM}Pushed to main${RESET}\n"
      echo ""
      _hdiv
      printf "  ${BOLD}${GREEN}🎯  The crew has their orders. Go build, Ebi.${RESET}\n"
      _hdiv
    else
      printf "  ${RED}✗  Push failed — check the repo${RESET}\n"
    fi
  else
    echo ""
    printf "  ${DIM}◌  Nothing staged — no push needed${RESET}\n"
  fi

  echo ""
}


# ------------------------------------------------------------------------------------------------------------------------

# Generic git add/commit/push — run from any repo directory
gp() {
  local PURPLE='\033[0;35m'
  local CYAN='\033[0;36m'
  local GREEN='\033[0;32m'
  local RED='\033[0;31m'
  local DIM='\033[2m'
  local BOLD='\033[1m'
  local RESET='\033[0m'

  _div()  { printf "  ${DIM}────────────────────────────────────────${RESET}\n"; }
  _hdiv() { printf "  ${DIM}════════════════════════════════════════${RESET}\n"; }

  _spin() {
    local msg="$1"; shift
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local i=0
    "$@" &
    local pid=$!
    while kill -0 $pid 2>/dev/null; do
      printf "\r  ${CYAN}${frames[$((i % 10))]}${RESET}  ${DIM}${msg}${RESET}"
      ((i++))
      sleep 0.08
    done
    wait $pid 2>/dev/null
    printf "\r\033[K"
  }

  # Check for changes
  if [[ -z "$(git status --porcelain)" ]]; then
    echo ""
    printf "  ${DIM}◌  Nothing to commit — working tree clean${RESET}\n"
    echo ""
    return 0
  fi

  echo ""
  _hdiv
  printf "  ${BOLD}${CYAN}⬆  Git Push${RESET}   ${DIM}$(git branch --show-current)${RESET}\n"
  _hdiv
  echo ""

  # Show changes
  printf "  ${BOLD}Changes:${RESET}\n"
  git status --porcelain | sed 's/^/    /'
  echo ""
  _div
  echo ""

  # Commit message — blank defaults to "✦ update"
  printf "  ${BOLD}Commit message${RESET} ${DIM}(blank = \"✦ update\")${RESET}:\n  ❯ "
  read -r MSG
  [[ -z "$MSG" ]] && MSG="✦ update"

  echo ""

  _spin "Staging..." git add -A
  printf "  ${GREEN}✦${RESET}  ${DIM}Staged. Mr. Repository is paying attention.${RESET}\n"

  _spin "Committing..." git commit -m "$MSG"
  printf "  ${GREEN}✦${RESET}  ${DIM}Committed: \"$MSG\"${RESET}\n"

  _spin "Pushing to main..." git push origin "$(git branch --show-current)"
  local push_status=$?

  if [[ $push_status -eq 0 ]]; then
    printf "  ${GREEN}✦${RESET}  ${DIM}Pushed to main. Mr. Repository caught it.${RESET}\n"
    echo ""
    _hdiv
    printf "  ${BOLD}${GREEN}🎯  Shipped. The repo has it. You can breathe now.${RESET}\n"
    _hdiv
  else
    printf "  ${RED}✗  Push failed — check the repo${RESET}\n"
  fi

  echo ""
}


# ------------------------------------------------------------------------------------------------------------------------



# nthtaste — extract nthtaste-drop.zip and deploy to project
nthtaste-deploy() {
  local BASE=~/workshop/"Nth Taste"/app-merged/app
  local DL=~/Downloads
  local ZIP="$DL/Nthtaste.zip"
  local EXTRACT_DIR="$DL/Nthtaste"

  local PURPLE='\033[0;35m'
  local CYAN='\033[0;36m'
  local GREEN='\033[0;32m'
  local YELLOW='\033[0;33m'
  local RED='\033[0;31m'
  local DIM='\033[2m'
  local BOLD='\033[1m'
  local RESET='\033[0m'

  _div()  { printf "  ${DIM}────────────────────────────────────────${RESET}\n"; }
  _hdiv() { printf "  ${DIM}════════════════════════════════════════${RESET}\n"; }

  _spin() {
    local msg="$1"; shift
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local i=0
    "$@" &
    local pid=$!
    while kill -0 $pid 2>/dev/null; do
      printf "\r  ${CYAN}${frames[$((i % 10))]}${RESET}  ${DIM}${msg}${RESET}"
      ((i++))
      sleep 0.08
    done
    wait $pid 2>/dev/null
    printf "\r\033[K"
  }

  echo ""
  _hdiv
  printf "  ${BOLD}${PURPLE}🥙  Nth Taste Deploy Pipeline${RESET}\n"
  _hdiv
  echo ""

  if [[ ! -f "$ZIP" ]]; then
    printf "  ${RED}✗  No Nthtaste.zip found in Downloads${RESET}\n"
    printf "  ${DIM}◌  Zip up your files with the destination folder structure inside, name it Nthtaste.zip, drop it in ~/Downloads${RESET}\n"
    echo ""
    return 1
  fi

  _spin "Unwrapping the drop..." unzip -o "$ZIP" -d "$EXTRACT_DIR" > /dev/null 2>&1
  printf "  ${GREEN}▸${RESET}  Drop unwrapped\n"

  # If the zip contained a single top-level folder matching its own name, flatten one level
  if [[ -d "$EXTRACT_DIR/Nthtaste" ]]; then
    EXTRACT_DIR="$EXTRACT_DIR/Nthtaste"
  fi

  echo ""
  _div
  printf "  ${BOLD}${CYAN}📬  Mirroring into the repo${RESET}\n"
  _div
  echo ""

  local moved=0
  local -a staged=()

  while IFS= read -r -d '' file; do
    local rel="${file#$EXTRACT_DIR/}"
    mkdir -p "$BASE/$(dirname "$rel")" 2>/dev/null
    cp "$file" "$BASE/$rel" 2>/dev/null
    if [[ $? -eq 0 ]]; then
      printf "  ${GREEN}✦${RESET}  ${BOLD}%-40s${RESET}\n" "$rel"
      staged+=("$rel")
      ((moved++))
    else
      printf "  ${RED}✗${RESET}  ${BOLD}%-40s${RESET}  ${RED}copy failed${RESET}\n" "$rel"
    fi
  done < <(find "$EXTRACT_DIR" -type f -print0)

  echo ""
  _div
  printf "  ${GREEN}✦ %d delivered${RESET}\n" $moved
  _div
  echo ""

  # Cleanup — remove the zip and extracted folder
  printf "  ${BOLD}${PURPLE}🧹  Clearing the counter${RESET}\n"
  echo ""
  rm -rf "$DL/Nthtaste" 2>/dev/null
  printf "  ${GREEN}✦${RESET}  ${DIM}Extracted folder — gone${RESET}\n"
  rm -f "$ZIP" 2>/dev/null
  printf "  ${GREEN}✦${RESET}  ${DIM}Nthtaste.zip — gone${RESET}\n"

  # Git push
  if [[ ${#staged[@]} -gt 0 ]]; then
    echo ""
    _div
    printf "  ${BOLD}${CYAN}🚀  Sending to the repo${RESET}\n"
    _div
    echo ""

    _spin "Staging..." git -C "$BASE" add "${staged[@]}" > /dev/null 2>&1
    printf "  ${GREEN}✦${RESET}  ${DIM}Staged${RESET}\n"

    _spin "Committing..." git -C "$BASE" commit -m "🥙 Architect dropped specs. The crew has their orders." > /dev/null 2>&1
    printf "  ${GREEN}✦${RESET}  ${DIM}Committed${RESET}\n"

    _spin "Pushing to main..." git -C "$BASE" push origin main > /dev/null 2>&1
    local push_status=$?

    if [[ $push_status -eq 0 ]]; then
      printf "  ${GREEN}✦${RESET}  ${DIM}Pushed to main${RESET}\n"
      echo ""
      _hdiv
      printf "  ${BOLD}${GREEN}🎯  The crew has their orders. Go build, Ebi.${RESET}\n"
      _hdiv
    else
      printf "  ${RED}✗  Push failed — check the repo${RESET}\n"
    fi
  else
    echo ""
    printf "  ${DIM}◌  Nothing staged — no push needed${RESET}\n"
  fi

  echo ""
}
alias qwen-serve='LLAMA_CACHE="/Volumes/LLM Library/llm-models" llama-server -hf unsloth/Qwen3.6-27B-GGUF:UD-Q4_K_XL -c 32768 -ngl 99 --jinja --no-mmproj --reasoning off --port 8080'
goto() {
  case "$1" in
    air) ssh ebi@Ebinezars-MacBook-Air.local ;;
    *) echo "Usage: goto air" ;;
  esac
}

airstart() {
  ssh ebi@Ebinezars-MacBook-Air.local '~/scripts/start-air-syndicate.sh'
}

airstatus() {
  ssh ebi@Ebinezars-MacBook-Air.local '
    CYAN="\033[1;36m"
    GREEN="\033[1;32m"
    RED="\033[1;31m"
    YELLOW="\033[1;33m"
    BLUE="\033[1;34m"
    BOLD="\033[1m"
    NC="\033[0m"

    echo ""
    echo -e "${CYAN}✈️  AIR SYNDICATE — STATUS CHECK${NC}"
    echo -e "${CYAN}────────────────────────────────────${NC}"
    echo ""
    echo -e "${BOLD}Crew roster:${NC}"

    for svc in backend frontend tunnel-backend tunnel-frontend colima dockercompose; do
      LINE=$(launchctl list | grep "com.airsyndicate.$svc" | head -1)
      PID=$(echo "$LINE" | awk "{print \$1}")
      if [ "$PID" != "-" ] && [ -n "$PID" ]; then
        printf "  ${GREEN}●${NC} %-20s ${GREEN}running${NC} (pid %s)\n" "$svc" "$PID"
      else
        printf "  ${RED}●${NC} %-20s ${RED}down${NC}\n" "$svc"
      fi
    done

    echo ""
    FRONTEND_URL=$(grep -o "https://[a-zA-Z0-9.-]*trycloudflare.com" ~/tunnel-frontend.log | tail -1)
    BACKEND_URL=$(grep -o "https://[a-zA-Z0-9.-]*trycloudflare.com" ~/tunnel-backend.log | tail -1)

    echo -e "${BOLD}Play URL:${NC}"
    echo -e "  ${YELLOW}🌍 $FRONTEND_URL${NC}"

    echo ""
    echo -e "${BOLD}Backend pulse:${NC}"
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$BACKEND_URL/api/routes/world")
    if [ "$RESPONSE" = "200" ]; then
      echo -e "  ${GREEN}✓ Responding (HTTP 200)${NC}"
    else
      echo -e "  ${RED}✗ Not responding as expected (HTTP $RESPONSE)${NC}"
    fi

    echo ""
    echo -e "${BOLD}Frontend pulse:${NC}"
    FRESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$FRONTEND_URL")
    if [ "$FRESPONSE" = "307" ] || [ "$FRESPONSE" = "200" ]; then
      echo -e "  ${GREEN}✓ Responding (HTTP $FRESPONSE)${NC}"
    else
      echo -e "  ${RED}✗ Not responding as expected (HTTP $FRESPONSE)${NC}"
    fi
    echo ""
    echo -e "${CYAN}────────────────────────────────────${NC}"
  '
}

# Airsyndicate — TASK.md deploy to project
movetask() {
  mv ~/Downloads/TASK.md /Users/ebi/Workshop/craftlane/games/air-syndicate/TASK.md
  echo "✅ TASK.md moved to air-syndicate"
}

# --- Move TASK.md to Air Syndicate Folder ---
movetask() {
  mv ~/Downloads/TASK.md /Users/ebi/Workshop/craftlane/games/air-syndicate/TASK.md
  echo "✅ TASK.md moved to air-syndicate"
}

# --- Prevent sleep on lid close (for long AI renders) ---

_stay_awake_msgs=(
    "☕ Staying up all night, just like you. No dreams for either of us."
    "🦉 Nocturnal mode: engaged. The GPU and I salute you."
    "🎬 Lights, camera, no sleep. This render waits for no one."
    "🔋 Sleep is for laptops with weaker resolve. Not tonight."
    "🚨 Insomnia.exe has been forcibly installed on this MacBook."
    "🌙 The moon's out, the fans are loud, and nobody's napping."
)

_let_sleep_msgs=(
    "😴 Alright, we both earned this. Sleep mode: restored."
    "🛏️ Tucking the laptop in. Sweet dreams, little GPU."
    "🌅 Mission complete. Let the fans finally rest."
    "🧸 Naptime unlocked. You've been a good machine."
    "🕊️ Peace has returned to the land of pmset."
    "💻 Powering down the grind. See you on the next render."
)

_awake_status_awake_msgs=(
    "🫡 Wide awake and grinding."
    "👀 Eyes open, fans spinning, no rest in sight."
    "⚡ Still caffeinated. Still committed."
    "🔥 Burning bright, refusing to blink."
)

_awake_status_asleep_msgs=(
    "💤 Sleepy and normal. As nature intended."
    "🐌 Chill mode. The laptop is allowed to rest now."
    "🧘 Zen mode: sleep is back on the table."
)

stay_awake() {
    echo "${_stay_awake_msgs[$((RANDOM % ${#_stay_awake_msgs[@]} + 1))]}"
    sudo pmset -a disablesleep 1
}

let_sleep() {
    echo "${_let_sleep_msgs[$((RANDOM % ${#_let_sleep_msgs[@]} + 1))]}"
    sudo pmset -a disablesleep 0
}

awake_status() {
    local sleep_state=$(pmset -g | grep -i "SleepDisabled")
    if echo "$sleep_state" | grep -q "1"; then
        echo "${_awake_status_awake_msgs[$((RANDOM % ${#_awake_status_awake_msgs[@]} + 1))]}  ($sleep_state)"
    else
        echo "${_awake_status_asleep_msgs[$((RANDOM % ${#_awake_status_asleep_msgs[@]} + 1))]}  ($sleep_state)"
    fi
}
# --- end sleep control ---

# --- ComfyUI venv shortcut ---
comfy_venv() {
    source ~/Workshop/craftlane/tools/ComfyUI/venv/bin/activate
    echo "🐍 ComfyUI venv activated. Ready to summon some pixels."
}

comfy_start() {
    comfy_venv
    cd ~/Workshop/craftlane/tools/ComfyUI
    echo "🚀 Launching ComfyUI..."
    python main.py
}
# --- end ComfyUI venv shortcut ---

# --- .Dot Files visibility ---
show_dotfiles() {
    echo "Now you see me"
    defaults write com.apple.finder AppleShowAllFiles YES
    killall Finder
}   

hide_dotfiles() {
    echo "Now you don't "
    defaults write com.apple.finder AppleShowAllFiles NO
    killall Finder
}


# ── FlightDeck OTA ────────────────────────────────────────────
flightdeck-flash() {
  local BIN=$(find ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" 2>/dev/null | head -1)
  if [ -z "$BIN" ]; then
    echo "❌ No .bin found. Compile first."
    return 1
  fi
  echo "🛫  FlightDeck OTA → 192.168.1.100"
  local MSGS=("Bribing the avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging the flight deck..." "Almost there, don't touch anything...")
  python3 ~/Library/Arduino15/packages/esp32/hardware/esp32/3.3.11/tools/espota.py \
    -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" 2>&1 | {
    local dots=0 idx=0
    while IFS= read -r -n1 c; do
      [[ "$c" != "." ]] && continue
      dots=$((dots+1))
      local pct=$((dots*100/550)); [[ $pct -gt 99 ]] && pct=99
      local f=$((pct/5)) bar=""
      for ((i=0;i<f;i++)); do bar+="█"; done
      for ((i=f;i<20;i++)); do bar+="░"; done
      (( dots % 80 == 0 )) && idx=$(( (idx+1) % 5 ))
      printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$idx]}"
    done
    printf "\r  [████████████████████] 100%%  Done!                    \n"
  }
  echo "✅  Rebooting... panel back at http://192.168.1.100"
}
alias fd-flash="flightdeck-flash"
# ── FlightDeck OTA ────────────────────────────────────────────
flightdeck-flash() {
  local BIN=$(find ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" 2>/dev/null | head -1)
  if [ -z "$BIN" ]; then
    echo "❌ No .bin found. Compile first."
    return 1
  fi
  echo "🛫  FlightDeck OTA → 192.168.1.100"
  local MSGS=("Bribing the avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging the flight deck..." "Almost there, don't touch anything...")
  python3 ~/Library/Arduino15/packages/esp32/hardware/esp32/3.3.11/tools/espota.py \
    -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" 2>&1 | {
    local dots=0 idx=0
    while IFS= read -r line; do
      for ((i=0; i<${#line}; i++)); do
        [[ "${line:$i:1}" != "." ]] && continue
        dots=$((dots+1))
        local pct=$((dots*100/550)); [[ $pct -gt 99 ]] && pct=99
        local f=$((pct/5)) bar=""
        for ((j=0;j<f;j++)); do bar+="█"; done
        for ((j=f;j<20;j++)); do bar+="░"; done
        (( dots % 80 == 0 )) && idx=$(( (idx+1) % 5 ))
        printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$idx]}"
      done
    done
    printf "\r  [████████████████████] 100%%  Done!                    \n"
  }
  echo "✅  Rebooting... panel back at http://192.168.1.100"
}
alias fd-flash="flightdeck-flash"

flightdeck-compile() {
  echo "🔧  Compiling FlightDeck..."
  local MSGS=("Crunching C++..." "Compiling LovyanGFX..." "Building HTML panel..." "Linking firmware..." "Almost done...")
  local step=0
  arduino-cli compile \
    --fqbn esp32:esp32:esp32s3 \
    --build-property 'build.usbmode=OTG' \
    --verbose \
    ~/Downloads/msfs_panel_v28 2>&1 | {
    local files=0 total=60 bar=""
    while IFS= read -r line; do
      # Count compiled files for progress
      if [[ "$line" == *"Compiling"* ]] || [[ "$line" == *"ar rcs"* ]]; then
        files=$((files+1))
        local pct=$((files*100/total)); [[ $pct -gt 99 ]] && pct=99
        local f=$((pct/5)) bar=""
        for ((i=0;i<f;i++)); do bar+="█"; done
        for ((i=f;i<20;i++)); do bar+="░"; done
        local idx=$((files % 5))
        printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$idx]}"
      fi
      # Print important lines
      if [[ "$line" == *"error:"* ]]; then
        printf "\n❌  %s\n" "$line"
      elif [[ "$line" == *"warning:"* ]]; then
        printf "\n⚠️   %s\n" "$line"
      elif [[ "$line" == "Sketch uses"* ]]; then
        printf "\r  [████████████████████] 100%%  Done!                    \n"
        echo "📦  $line"
      elif [[ "$line" == "Global variables"* ]]; then
        echo "💾  $line"
      fi
    done
  }
  local EXIT=${PIPESTATUS[0]}
  echo ""
  if (( EXIT == 0 )); then
    echo "✅  Compile successful!"
  else
    echo "❌  Compile failed — check errors above"
  fi
}

flightdeck-flash() {
  local BIN=$(find ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" 2>/dev/null | head -1)
  if [ -z "$BIN" ]; then
    echo "❌ No .bin found. Compile first."
    return 1
  fi
  local SIZE=$(du -h "$BIN" | cut -f1)
  echo "🛫  FlightDeck OTA → 192.168.1.100 ($SIZE)"
  echo ""
  local MSGS=("Bribing the avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging the flight deck..." "Almost there...")
  local i=0
  local SPIN=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  python3 ~/Library/Arduino15/packages/esp32/hardware/esp32/3.3.11/tools/espota.py \
    -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" > /tmp/ota_out.txt 2>&1 &
  local PID=$!
  local frame=0
  while kill -0 $PID 2>/dev/null; do
    local spin="${SPIN[$((frame % 10))]}"
    local msg="${MSGS[$((frame / 10 % 5))]}"
    printf "\r  %s  %s  " "$spin" "$msg"
    frame=$((frame + 1))
    sleep 0.1
  done
  wait $PID
  local EXIT=$?
  printf "\r  ✅  Upload complete!                    \n"
  echo ""
  if [ $EXIT -eq 0 ]; then
    echo "✅  Rebooting... panel back at http://192.168.1.100"
  else
    echo "❌  Upload failed:"
    cat /tmp/ota_out.txt
  fi
}
alias fd-compile="flightdeck-compile"
alias fd-upload="fd-compile && fd-flash"

flightdeck-flash() {
  local BIN=$(find ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" -print0 | xargs -0 ls -t 2>/dev/null | head -1)
  if [ -z "$BIN" ]; then
    echo "❌ No .bin found. Compile first."
    return 1
  fi
  local AGE=$(( $(date +%s) - $(stat -f %m "$BIN") ))
  echo "🛫  FlightDeck OTA → 192.168.1.100"
  echo "📦  Binary: $BIN"
  echo "🕐  Compiled ${AGE}s ago"
  if [ $AGE -gt 300 ]; then
    echo "⚠️   Warning: bin is over 5 minutes old — did compile actually run?"
  fi
  local MSGS=("Bribing the avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging the flight deck..." "Almost there, don't touch anything...")
  python3 ~/Library/Arduino15/packages/esp32/hardware/esp32/3.3.11/tools/espota.py \
    -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" 2>&1 | {
    local dots=0 idx=0
    while IFS= read -r line; do
      for ((i=0; i<${#line}; i++)); do
        [[ "${line:$i:1}" != "." ]] && continue
        dots=$((dots+1))
        local pct=$((dots*100/550)); [[ $pct -gt 99 ]] && pct=99
        local f=$((pct/5)) bar=""
        for ((j=0;j<f;j++)); do bar+="█"; done
        for ((j=f;j<20;j++)); do bar+="░"; done
        (( dots % 80 == 0 )) && idx=$(( (idx+1) % 5 ))
        printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$idx]}"
      done
    done
    printf "\r  [████████████████████] 100%%  Done!                    \n"
  }
  echo "✅  Rebooting... panel back at http://192.168.1.100"
}
alias fd-flash="flightdeck-flash"

# ─────────────────────────────────────────────
# Works On My Mac
# Qwen 3.5 9B Local Coding / Agent Model
# 256K Context
# ─────────────────────────────────────────────

export QWEN_MODEL="/Users/ebi/Workshop/craftlane/tools/LLMs/llm-models/Qwen3.5-9B-UD-Q4_K_XL.gguf"
export QWEN_PORT="9931"
export QWEN_PID="/tmp/qwen-llama.pid"
export QWEN_LOG="/tmp/qwen-llama.log"

qwen-start() {
    if [ -f "$QWEN_PID" ] && kill -0 "$(cat "$QWEN_PID")" 2>/dev/null; then
        echo "Works On My Mac is already running on port $QWEN_PORT"
        return
    fi

    echo "Starting Works On My Mac..."
    echo "Model: Qwen 3.5 9B"
    echo "Context: 256K"

    nohup llama-server \
        -m "$QWEN_MODEL" \
        -ngl 99 \
        -c 262144 \
        --parallel 1 \
        --flash-attn on \
        --cache-type-k q8_0 \
        --cache-type-v q8_0 \
        --port "$QWEN_PORT" \
        --alias works-on-my-mac \
        > "$QWEN_LOG" 2>&1 &

    echo $! > "$QWEN_PID"

    sleep 3

    if kill -0 "$(cat "$QWEN_PID")" 2>/dev/null; then
        echo ""
        echo "Works On My Mac started."
        echo "PID: $(cat "$QWEN_PID")"
        echo "API: http://127.0.0.1:$QWEN_PORT/v1"
        echo "Context: 256K"
        echo "Log: $QWEN_LOG"
    else
        echo ""
        echo "Works On My Mac failed to start."
        echo "Last log entries:"
        tail -40 "$QWEN_LOG"
        rm -f "$QWEN_PID"
    fi
}

qwen-stop() {
    if [ ! -f "$QWEN_PID" ]; then
        echo "Works On My Mac is not running."
        return
    fi

    PID="$(cat "$QWEN_PID")"

    if kill -0 "$PID" 2>/dev/null; then
        echo "Stopping Works On My Mac..."
        kill "$PID"

        while kill -0 "$PID" 2>/dev/null; do
            sleep 1
        done

        echo "Works On My Mac stopped."
    else
        echo "Works On My Mac process is already stopped."
    fi

    rm -f "$QWEN_PID"
}

qwen-status() {
    if [ -f "$QWEN_PID" ] && kill -0 "$(cat "$QWEN_PID")" 2>/dev/null; then
        echo "Works On My Mac is running."
        echo "Model: Qwen 3.5 9B"
        echo "PID: $(cat "$QWEN_PID")"
        echo "Context: 256K"
        echo "API: http://127.0.0.1:$QWEN_PORT/v1"
    else
        echo "Works On My Mac is stopped."
    fi
}

qwen-log() {
    if [ -f "$QWEN_LOG" ]; then
        tail -f "$QWEN_LOG"
    else
        echo "No Works On My Mac log found."
    fi
}export OCI_CLI_AUTH=security_token
