# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║                                                                                          ║
# ║ TH3ERV  /  ZSH COMMAND CENTER                                                            ║
# ║ macOS development shell configuration  •  ~/.zshrc                                       ║
# ║                                                                                          ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ DESIGN  Structured modules • boxed command cards • concise operational notes             ║
# ║ RELOAD  source ~/.zshrc                                                                  ║
# ║ NOTE    Executable behavior is preserved; this pass changes comments/spacing only.       ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LEGEND  /  DOCUMENTATION STYLE                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Each logical block has one LINE GUIDE before it; explanatory comments never interrupt    │
# │ the Zsh code.                                                                            │
# │ The guide mirrors executable lines in order and shows a short preview plus a             │
# │ plain-English explanation.                                                               │
# │ Complex workflows also get a FLOW diagram so the overall path is visible before the      │
# │ detailed line map.                                                                       │
# │ Existing functional comments and disabled commands are preserved inside the original     │
# │ code.                                                                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ MASTER FLOW  /  SHELL STARTUP                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Interactive Zsh starts                                                                   │
# │         │                                                                                │
# │         ▼                                                                                │
# │ Session recording guard → terminal-size sync → startup banner / fastfetch                │
# │         │                                                                                │
# │         ▼                                                                                │
# │ Powerlevel10k bootstrap → private environment → history / completion / plugins           │
# │         │                                                                                │
# │         ▼                                                                                │
# │ Navigation + file tools + PATH + Git / CLI aliases                                       │
# │         │                                                                                │
# │         ├─ Project automation: ThoughtForge / Nth Taste / generic Git push               │
# │         ├─ Remote control: MacBook Air / Air Syndicate                                   │
# │         ├─ macOS helpers: sleep / ComfyUI / Finder                                       │
# │         ├─ Hardware toolchain: FlightDeck compile + OTA flash                            │
# │         └─ Local AI runtime: Qwen llama-server controls                                  │
# │                          │                                                               │
# │                          ▼                                                               │
# │                     Shell ready                                                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 01  /  TERMINAL FOUNDATION                                                               ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ Session capture, terminal sizing, startup presentation, prompt bootstrap and private     ║
# ║ environment loading.                                                                     ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  SESSION RECORDING                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Record genuine interactive terminal sessions to ~/.session_transcript.log so cplast can  │
# │ copy command output after the fact. Background shells are explicitly excluded.           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  SESSION RECORDING                                                         │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  if [ -z "$IN_SCRIPT_RECORDING" ] && [ -t 0 ]; then                                   │
# │     ↳ Test this condition before entering the guarded block: [ -z                        │
# │ "$IN_SCRIPT_RECORDING" ] && [ -t 0 ].                                                    │
# │ 02  export IN_SCRIPT_RECORDING=1                                                         │
# │     ↳ Export IN_SCRIPT_RECORDING=1 so this value is available to this shell and child    │
# │ processes.                                                                               │
# │ 03  exec script -q ~/.session_transcript.log                                             │
# │     ↳ Replace the current shell process with script(1), recording the interactive        │
# │ terminal session to the transcript file.                                                 │
# │ 04  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

if [ -z "$IN_SCRIPT_RECORDING" ] && [ -t 0 ]; then
    export IN_SCRIPT_RECORDING=1
    exec script -q ~/.session_transcript.log
fi

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  TERMINAL DIMENSIONS                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Resynchronize LINES and COLUMNS from the real TTY before every prompt so wrapping and    │
# │ right-prompt positioning remain accurate.                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  _resync_terminal_size                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Refresh terminal dimensions — Reads `stty size` and updates Zsh LINES/COLUMNS before     │
# │ each prompt.                                                                             │
# │ Usage: _resync_terminal_size                                                             │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  _resync_terminal_size                                                     │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  _resync_terminal_size() {                                                            │
# │     ↳ Begin the _resync_terminal_size function definition; commands inside this block    │
# │ run when _resync_terminal_size is invoked.                                               │
# │ 02  local sz=($(stty size 2>/dev/null))                                                  │
# │     ↳ Declare function-local variable(s) for this invocation: sz=($(stty size            │
# │ 2>/dev/null)).                                                                           │
# │ 03  if [ -n "$sz[1]" ]; then                                                             │
# │     ↳ Test this condition before entering the guarded block: [ -n "$sz[1]" ].            │
# │ 04  LINES=$sz[1]                                                                         │
# │     ↳ Update Zsh’s idea of the terminal row count from stty output.                      │
# │ 05  COLUMNS=$sz[2]                                                                       │
# │     ↳ Update Zsh’s idea of the terminal column count from stty output.                   │
# │ 06  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 07  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 08  autoload -Uz add-zsh-hook                                                            │
# │     ↳ Load Zsh’s add-zsh-hook helper without creating aliases, ready to register shell   │
# │ lifecycle hooks.                                                                         │
# │ 09  add-zsh-hook precmd _resync_terminal_size                                            │
# │     ↳ Run _resync_terminal_size immediately before every prompt is drawn.                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

_resync_terminal_size() {
  local sz=($(stty size 2>/dev/null))
  if [ -n "$sz[1]" ]; then
    LINES=$sz[1]
    COLUMNS=$sz[2]
  fi
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _resync_terminal_size

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  STARTUP PRESENTATION                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Render the centered TH3ERV figlet banner, show fastfetch, then print a randomly selected │
# │ colored greeting.                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  STARTUP PRESENTATION                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  figlet -f univers "TH3ERV" | while IFS= read -r line;…                               │
# │     ↳ Render the TH3ERV text as ASCII art, center each line using the terminal width,    │
# │ then colorize the result with lolcat.                                                    │
# │ 02  padding=$(( (COLUMNS - ${#line}) / 2 ))                                              │
# │     ↳ Assign padding the value/expression $(( (COLUMNS - ${#line}) / 2 )) for later      │
# │ use in this block.                                                                       │
# │ 03  printf "%${padding}s%s\n" "" "$line"                                                 │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 04  done | lolcat --freq 0.2 --seed 40                                                   │
# │     ↳ Finish the figlet-centering loop and pipe all centered banner lines into lolcat    │
# │ for deterministic rainbow coloring.                                                      │
# │ 05  fastfetch                                                                            │
# │     ↳ Display the Fastfetch system-information summary during interactive shell          │
# │ startup.                                                                                 │
# │ 06  _greetings=(                                                                         │
# │     ↳ Start the _greetings array; subsequent entries belong to this collection until     │
# │ the closing parenthesis.                                                                 │
# │ 07  "Terminal's warmed up. Let's break something beautifu…                               │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 08  "Welcome back, chaos engineer."                                                      │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 09  "Another day, another commit message you'll regret."                                 │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 10  "Systems nominal. Mistakes pending."                                                 │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 11  "You. Me. This shell. Let's cause some bugs."                                        │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 12  "Booting sarcasm module... done."                                                    │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 13  "Coffee not included. Bugs are free though."                                         │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 14  "Loading motivation... 404 not found."                                               │
# │     ↳ Add another possible random startup greeting.                                      │
# │ 15  )                                                                                    │
# │     ↳ Close the current array definition.                                                │
# │ 16  _greeting_colors=(39 141 212 114 226 208 87 183 209 7…                               │
# │     ↳ Assign _greeting_colors the value/expression (39 141 212 114 226 208 87 183 209    │
# │ 75) for later use in this block.                                                         │
# │ 17  _g="${_greetings[$((RANDOM % ${#_greetings[@]} + 1))]…                               │
# │     ↳ Assign _g the value/expression "${_greetings[$((RANDOM % ${#_greetings[@]} +       │
# │ 1))]}" for later use in this block.                                                      │
# │ 18  _gc="${_greeting_colors[$((RANDOM % ${#_greeting_colo…                               │
# │     ↳ Assign _gc the value/expression "${_greeting_colors[$((RANDOM %                    │
# │ ${#_greeting_colors[@]} + 1))]}" for later use in this block.                            │
# │ 19  echo -e "\033[38;5;${_gc}m${_g}\033[0m"                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 20  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  POWERLEVEL10K BOOTSTRAP                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Enable quiet Powerlevel10k instant prompt loading when its cached bootstrap file exists. │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  POWERLEVEL10K BOOTSTRAP                                                   │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet                                         │
# │     ↳ Set Powerlevel10k instant-prompt mode globally to quiet, suppressing its startup   │
# │ warnings/output.                                                                         │
# │ 02  if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instan…                               │
# │     ↳ Test this condition before entering the guarded block: [[ -r                       │
# │ "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]].                 │
# │ 03  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-…                               │
# │     ↳ Load and execute                                                                   │
# │ "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" in the current      │
# │ shell so its functions/settings become available here.                                   │
# │ 04  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

#source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

#[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  PRIVATE ENVIRONMENT                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Load ~/.env.secrets when present. This keeps tokens and private environment values       │
# │ outside the main shell config.                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  PRIVATE ENVIRONMENT                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  [ -f ~/.env.secrets ] && source ~/.env.secrets                                       │
# │     ↳ If ~/.env.secrets exists, source it into the current shell so private              │
# │ environment variables become available.                                                  │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

[ -f ~/.env.secrets ] && source ~/.env.secrets

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 02  /  SHELL EXPERIENCE                                                                  ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ History, completion, interactive plugins, navigation, file viewing, Git helpers and      ║
# ║ everyday terminal shortcuts.                                                             ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  HISTORY                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Persist and share Zsh history across sessions while reducing duplicate entries and       │
# │ keeping history expansion reviewable.                                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  HISTORY                                                                   │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  HISTFILE=$HOME/.zhistory                                                             │
# │     ↳ Set the file where Zsh persists command history.                                   │
# │ 02  SAVEHIST=1000                                                                        │
# │     ↳ Set how many history entries Zsh writes to the persistent history file.            │
# │ 03  HISTSIZE=999                                                                         │
# │     ↳ Set the maximum number of history entries kept in memory for this shell.           │
# │ 04  setopt share_history                                                                 │
# │     ↳ Share newly entered history entries between concurrently running Zsh sessions.     │
# │ 05  setopt hist_expire_dups_first                                                        │
# │     ↳ When trimming history, remove duplicate entries before unique entries.             │
# │ 06  setopt hist_ignore_dups                                                              │
# │     ↳ Avoid storing a command when it is identical to the immediately previous history   │
# │ entry.                                                                                   │
# │ 07  setopt hist_verify                                                                   │
# │     ↳ Show expanded history substitutions for review instead of executing them           │
# │ immediately.                                                                             │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

HISTFILE=$HOME/.zhistory
SAVEHIST=1000
HISTSIZE=999
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  HISTORY SEARCH KEYS                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Bind Up/Down arrows to prefix-aware history search based on text already entered at the  │
# │ prompt.                                                                                  │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  HISTORY SEARCH KEYS                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  bindkey '^[[A' history-search-backward                                               │
# │     ↳ Bind the Up-arrow escape sequence to prefix-aware backward history search.         │
# │ 02  bindkey '^[[B' history-search-forward                                                │
# │     ↳ Bind the Down-arrow escape sequence to prefix-aware forward history search.        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  INTERACTIVE PLUGINS                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Load Zsh autosuggestions and syntax highlighting from Homebrew-managed installations.    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  INTERACTIVE PLUGINS                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  ZSH_AUTOSUGGEST_USE_ASYNC=0                                                          │
# │     ↳ Disable asynchronous mode in zsh-autosuggestions so suggestions are computed       │
# │ synchronously.                                                                           │
# │ 02  source /opt/homebrew/share/zsh-autosuggestions/zsh-au…                               │
# │     ↳ Load the Homebrew-installed zsh-autosuggestions plugin.                            │
# │ 03  source /opt/homebrew/share/zsh-syntax-highlighting/zs…                               │
# │     ↳ Load the Homebrew-installed zsh-syntax-highlighting plugin.                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

ZSH_AUTOSUGGEST_USE_ASYNC=0
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  ls                                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Premium file listing — Replaces traditional ls with a one-item-per-line eza view, icons, │
# │ color and directory-first ordering, then applies ~/.coloreza.py.                         │
# │ Usage: ls [path] [eza-options]                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  ls                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  function ls() {                                                                      │
# │     ↳ Begin the ls function definition; commands inside this block run when ls is        │
# │ invoked.                                                                                 │
# │ 02  script -q /dev/null eza -1 --icons --color=always --g…                               │
# │     ↳ Run eza through script(1) to preserve terminal-style color output, then pipe it    │
# │ through the custom color post-processor.                                                 │
# │ 03  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

function ls() {
  script -q /dev/null eza -1 --icons --color=always --group-directories-first "$@" | python3 ~/.coloreza.py
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  lt                                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Directory tree — Shows an eza tree up to five levels deep while excluding common         │
# │ generated, cache and container-heavy directories.                                        │
# │ Usage: lt [path]                                                                         │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  lt                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  function lt() {                                                                      │
# │     ↳ Begin the lt function definition; commands inside this block run when lt is        │
# │ invoked.                                                                                 │
# │ 02  script -q /dev/null eza -TL 5 --icons --color=always …                               │
# │     ↳ Run eza through script(1) to preserve terminal-style color output, then pipe it    │
# │ through the custom color post-processor.                                                 │
# │ 03  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

function lt() {
  script -q /dev/null eza -TL 5 --icons --color=always --group-directories-first --ignore-glob="node_modules|.git|__pycache__|dist|build|.venv|*.egg-info|Library|Group Containers|Containers" "$@" | python3 ~/.coloreza.py
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  _strip_ansi                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ ANSI cleaner — Removes terminal color/control sequences from stdin via ~/.strip_ansi.py  │
# │ so copied output is plain text.                                                          │
# │ Usage: _strip_ansi                                                                       │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  _strip_ansi                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  _strip_ansi() {                                                                      │
# │     ↳ Begin the _strip_ansi function definition; commands inside this block run when     │
# │ _strip_ansi is invoked.                                                                  │
# │ 02  python3 ~/.strip_ansi.py                                                             │
# │     ↳ Run the custom Python filter that removes ANSI escape/control sequences from       │
# │ piped text.                                                                              │
# │ 03  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

_strip_ansi() {
  python3 ~/.strip_ansi.py
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  cc                                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Run + copy output — Runs any command, shows stdout/stderr in the terminal, strips ANSI   │
# │ escapes and copies the clean output to the macOS clipboard.                              │
# │ Usage: cc <command> [args...]                                                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  cc                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  cc() {                                                                               │
# │     ↳ Begin the cc function definition; commands inside this block run when cc is        │
# │ invoked.                                                                                 │
# │ 02  "$@" 2>&1 | tee /dev/tty | _strip_ansi | pbcopy                                      │
# │     ↳ Execute the command and arguments passed to cc, merge stderr into stdout,          │
# │ display the output, clean ANSI escapes, and copy it to the clipboard.                    │
# │ 03  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

cc() {
  "$@" 2>&1 | tee /dev/tty | _strip_ansi | pbcopy
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  cplast                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Copy previous output — Copies output from the last N commands in the recorded terminal   │
# │ transcript. Defaults to the most recent command.                                         │
# │ Usage: cplast [N]                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  cplast                                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ cplast [N]                                                                               │
# │    │                                                                                     │
# │    ├─ validate N ── invalid → print usage → return                                       │
# │    │                                                                                     │
# │    ├─ transcript exists? ── no → report missing transcript → return                      │
# │    │                                                                                     │
# │    ├─ find recent prompt boundaries in ~/.session_transcript.log                         │
# │    │                                                                                     │
# │    ├─ extract output for the last N command(s)                                           │
# │    │                                                                                     │
# │    └─ strip ANSI → pbcopy → print confirmation                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  cplast                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  cplast() {                                                                           │
# │     ↳ Begin the cplast function definition; commands inside this block run when cplast   │
# │ is invoked.                                                                              │
# │ 02  local N="${1:-1}"                                                                    │
# │     ↳ Declare function-local variable(s) for this invocation: N="${1:-1}".               │
# │ 03  if ! [[ "$N" =~ ^[0-9]+$ ]] || [ "$N" -lt 1 ]; then                                  │
# │     ↳ Test this condition before entering the guarded block: ! [[ "$N" =~ ^[0-9]+$ ]]    │
# │ || [ "$N" -lt 1 ].                                                                       │
# │ 04  echo "Usage: cplast [N]  (N must be a positive number…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 06  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 07  local log="$HOME/.session_transcript.log"                                            │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ log="$HOME/.session_transcript.log".                                                     │
# │ 08  if [ ! -f "$log" ]; then                                                             │
# │     ↳ Test this condition before entering the guarded block: [ ! -f "$log" ].            │
# │ 09  echo "No session transcript found."                                                  │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 10  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 11  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 12  local -a prompt_lines                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: -a prompt_lines.           │
# │ 13  prompt_lines=($(grep -n "╭─" "$log" | cut -d: -f1))                                  │
# │     ↳ Assign prompt_lines the value/expression ($(grep -n "╭─" "$log" | cut -d: -f1))    │
# │ for later use in this block.                                                             │
# │ 14  local n=${#prompt_lines[@]}                                                          │
# │     ↳ Declare function-local variable(s) for this invocation: n=${#prompt_lines[@]}.     │
# │ 15  if [ "$N" -ge "$n" ]; then                                                           │
# │     ↳ Test this condition before entering the guarded block: [ "$N" -ge "$n" ].          │
# │ 16  echo "Not enough command history yet (only $((n-1)) c…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 17  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 18  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 19  local start=$((prompt_lines[n-N] + 2))                                               │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ start=$((prompt_lines[n-N] + 2)).                                                        │
# │ 20  local end=$((prompt_lines[n] - 1))                                                   │
# │     ↳ Declare function-local variable(s) for this invocation: end=$((prompt_lines[n] -   │
# │ 1)).                                                                                     │
# │ 21  if [ "$end" -lt "$start" ]; then                                                     │
# │     ↳ Test this condition before entering the guarded block: [ "$end" -lt "$start" ].    │
# │ 22  echo "No output to copy."                                                            │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 23  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 24  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 25  sed -n "${start},${end}p" "$log" | _strip_ansi | pbco…                               │
# │     ↳ Extract only the calculated transcript line range, strip terminal escapes, and     │
# │ copy the resulting plain text to the clipboard.                                          │
# │ 26  if [ "$N" -eq 1 ]; then                                                              │
# │     ↳ Test this condition before entering the guarded block: [ "$N" -eq 1 ].             │
# │ 27  echo "✔ Copied last command's output to clipboard."                                  │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 28  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 29  echo "✔ Copied last $N commands' output to clipboard."                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 30  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 31  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  SMART NAVIGATION                                                              │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Initialize zoxide for frecency-based directory jumping. The cd alias below redirects     │
# │ normal cd usage to zoxide.                                                               │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  SMART NAVIGATION                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  eval "$(zoxide init zsh)"                                                            │
# │     ↳ Initialize zoxide for Zsh by evaluating the shell integration code it generates.   │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

eval "$(zoxide init zsh)"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  cd                                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Smart cd — Redirects normal `cd` commands to zoxide (`z`) for frecency-based navigation. │
# │ Usage: cd <path>                                                                         │
# │ Note: This alias normally shadows the later custom cd() function.                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  cd                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias cd="z"                                                                         │
# │     ↳ Temporarily map cd to zoxide’s z command; a later cd() function in this file       │
# │ supersedes this alias during normal function resolution.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias cd="z"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  NODE & NVM                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Initialize NVM from ~/.nvm and expose its shell integration when installed.              │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  NODE & NVM                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  export NVM_DIR="$HOME/.nvm"                                                          │
# │     ↳ Export NVM_DIR="$HOME/.nvm" so this value is available to this shell and child     │
# │ processes.                                                                               │
# │ 02  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                                     │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# │ 03  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bas…                               │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  PATH EXTENSIONS                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Add the webOS CLI, Visual Studio Code CLI and ~/.local/bin to the interactive command    │
# │ search path.                                                                             │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  PATH EXTENSIONS                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  export PATH="$HOME/.nvm/versions/node/v22.16.0/lib/no…                               │
# │     ↳ Export                                                                             │
# │ PATH="$HOME/.nvm/versions/node/v22.16.0/lib/node_modules/@webos-tools/cli/bin:$PATH"     │
# │ so this value is available to this shell and child processes.                            │
# │ 02  export PATH="$PATH:/Applications/Visual Studio Code.a…                               │
# │     ↳ Export PATH="$PATH:/Applications/Visual Studio                                     │
# │ Code.app/Contents/Resources/app/bin" so this value is available to this shell and        │
# │ child processes.                                                                         │
# │ 03  export PATH="$HOME/.local/bin:$PATH"                                                 │
# │     ↳ Export PATH="$HOME/.local/bin:$PATH" so this value is available to this shell      │
# │ and child processes.                                                                     │
# │ 04  (( ! ${+functions[p10k]} )) || p10k finalize                                         │
# │     ↳ If the p10k function exists, finalize Powerlevel10k initialization after the       │
# │ rest of the early shell setup.                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

export PATH="$HOME/.nvm/versions/node/v22.16.0/lib/node_modules/@webos-tools/cli/bin:$PATH"
export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
export PATH="$HOME/.local/bin:$PATH"

(( ! ${+functions[p10k]} )) || p10k finalize

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  FZF                                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Load fzf Zsh integration for fuzzy completion and interactive key bindings.              │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  FZF                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  eval "$(fzf --zsh)"                                                                  │
# │     ↳ Load fzf’s Zsh integration, including key bindings and shell completion helpers.   │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

eval "$(fzf --zsh)"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  cat                                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Better cat — Uses bat instead of traditional cat for syntax-highlighted file viewing.    │
# │ Usage: cat <file>                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  cat                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias cat="bat"                                                                      │
# │     ↳ Create the cat shortcut so typing it expands to "bat".                             │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias cat="bat"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  bat                                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Dracula bat — Applies the Dracula theme whenever bat is invoked.                         │
# │ Usage: bat <file>                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  bat                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias bat="bat --theme=Dracula"                                                      │
# │     ↳ Create the bat shortcut so typing it expands to "bat --theme=Dracula".             │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias bat="bat --theme=Dracula"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  lg                                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Lazygit — Opens the lazygit terminal UI.                                                 │
# │ Usage: lg                                                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  lg                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias lg="lazygit"                                                                   │
# │     ↳ Create the lg shortcut so typing it expands to "lazygit".                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias lg="lazygit"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  help                                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ TLDR help — Shows concise community-maintained examples for a command using tldr.        │
# │ Usage: help <command>                                                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  help                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias help="tldr"                                                                    │
# │     ↳ Create the help shortcut so typing it expands to "tldr".                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias help="tldr"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  cd                                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Git-aware directory change — Uses zoxide to change directory and runs onefetch           │
# │ automatically when the destination is a Git repository.                                  │
# │ Usage: cd <path>                                                                         │
# │ Note: The earlier `alias cd="z"` normally expands first, so this function is effectively │
# │ shadowed during ordinary interactive use.                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  cd                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  function cd() {                                                                      │
# │     ↳ Begin the cd function definition; commands inside this block run when cd is        │
# │ invoked.                                                                                 │
# │ 02  z "$@" && if git rev-parse --git-dir > /dev/null 2>&1…                               │
# │     ↳ Ask zoxide to change directory using the supplied arguments; continue only if      │
# │ the directory change succeeds.                                                           │
# │ 03  onefetch                                                                             │
# │     ↳ Display a onefetch summary for the Git repository that was just entered.           │
# │ 04  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 05  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

function cd() {
  z "$@" && if git rev-parse --git-dir > /dev/null 2>&1; then
    onefetch
  fi
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  EZA COLOR SYSTEM                                                              │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Define custom colors for directories, links, executables and common development file     │
# │ types.                                                                                   │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  EZA COLOR SYSTEM                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  export EZA_COLORS="\                                                                 │
# │     ↳ Begin the EZA_COLORS environment string; the trailing backslash continues the      │
# │ value onto the next physical line.                                                       │
# │ 02  di=38;5;141:\                                                                        │
# │     ↳ Add the eza color rule `di=38;5;141:` to the same EZA_COLORS string.               │
# │ 03  ln=38;5;212:\                                                                        │
# │     ↳ Add the eza color rule `ln=38;5;212:` to the same EZA_COLORS string.               │
# │ 04  ex=38;5;84:\                                                                         │
# │     ↳ Add the eza color rule `ex=38;5;84:` to the same EZA_COLORS string.                │
# │ 05  fi=2:\                                                                               │
# │     ↳ Add the eza color rule `fi=2:` to the same EZA_COLORS string.                      │
# │ 06  *.js=38;5;220:\                                                                      │
# │     ↳ Add the eza color rule `*.js=38;5;220:` to the same EZA_COLORS string.             │
# │ 07  *.ts=38;5;39:\                                                                       │
# │     ↳ Add the eza color rule `*.ts=38;5;39:` to the same EZA_COLORS string.              │
# │ 08  *.json=38;5;196:\                                                                    │
# │     ↳ Add the eza color rule `*.json=38;5;196:` to the same EZA_COLORS string.           │
# │ 09  *.md=38;5;117:\                                                                      │
# │     ↳ Add the eza color rule `*.md=38;5;117:` to the same EZA_COLORS string.             │
# │ 10  *.html=38;5;208:\                                                                    │
# │     ↳ Add the eza color rule `*.html=38;5;208:` to the same EZA_COLORS string.           │
# │ 11  *.css=38;5;171:\                                                                     │
# │     ↳ Add the eza color rule `*.css=38;5;171:` to the same EZA_COLORS string.            │
# │ 12  *.env=38;5;196:\                                                                     │
# │     ↳ Add the eza color rule `*.env=38;5;196:` to the same EZA_COLORS string.            │
# │ 13  *.sh=38;5;114:\                                                                      │
# │     ↳ Add the eza color rule `*.sh=38;5;114:` to the same EZA_COLORS string.             │
# │ 14  *.png=38;5;213:\                                                                     │
# │     ↳ Add the eza color rule `*.png=38;5;213:` to the same EZA_COLORS string.            │
# │ 15  *.jpg=38;5;213:\                                                                     │
# │     ↳ Add the eza color rule `*.jpg=38;5;213:` to the same EZA_COLORS string.            │
# │ 16  *.svg=38;5;213:\                                                                     │
# │     ↳ Add the eza color rule `*.svg=38;5;213:` to the same EZA_COLORS string.            │
# │ 17  *.zip=38;5;227:\                                                                     │
# │     ↳ Add the eza color rule `*.zip=38;5;227:` to the same EZA_COLORS string.            │
# │ 18  *.gitignore=38;5;242:"                                                               │
# │     ↳ Add the eza color rule `*.gitignore=38;5;242:` to the same EZA_COLORS string.      │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  ??                                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Copilot prompt — Opens GitHub Copilot CLI in prompt mode for shell/technical assistance. │
# │ Usage: ?? "question"                                                                     │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  ??                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias '??'='gh copilot -p'                                                           │
# │     ↳ Create the ?? shortcut so typing it expands to 'gh copilot -p'.                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias '??'='gh copilot -p'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  git?                                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Copilot Git prompt — Starts a Git-focused Copilot CLI prompt prefixed with “git command  │
# │ to”.                                                                                     │
# │ Usage: git? "task"                                                                       │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  git?                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias 'git?'='gh copilot -p "git command to"'                                        │
# │     ↳ Create the git? shortcut so typing it expands to 'gh copilot -p "git command       │
# │ to"'.                                                                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias 'git?'='gh copilot -p "git command to"'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  api                                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ HTTPie shortcut — Short alias for the HTTPie `http` command.                             │
# │ Usage: api <method/url/options>                                                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  api                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias api="http"                                                                     │
# │     ↳ Create the api shortcut so typing it expands to "http".                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias api="http"

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 03  /  DAILY UTILITIES                                                                   ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ Gaming, Pomodoro, developer environment, dashboard, Ollama, Tandem and Ranger shortcuts. ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  gameon                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Start game mode — Launches Steam using macOS `open -a` and prints a confirmation         │
# │ message.                                                                                 │
# │ Usage: gameon                                                                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  gameon                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  function gameon() {                                                                  │
# │     ↳ Begin the gameon function definition; commands inside this block run when gameon   │
# │ is invoked.                                                                              │
# │ 02  echo "🎮 Starting Steam..."                                                           │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 03  open -a Steam                                                                        │
# │     ↳ Ask macOS Launch Services to open the Steam application.                           │
# │ 04  echo "✔ Steam launched! Have fun!"                                                   │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

function gameon() {
  echo "🎮 Starting Steam..."
  open -a Steam
  echo "✔ Steam launched! Have fun!"
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  gameoff                                                                     │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Stop game mode — Force-stops Steam IPC/app processes plus Wine helpers, then prints      │
# │ current system uptime.                                                                   │
# │ Usage: gameoff                                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  gameoff                                                                   │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  function gameoff() {                                                                 │
# │     ↳ Begin the gameoff function definition; commands inside this block run when         │
# │ gameoff is invoked.                                                                      │
# │ 02  echo "🎮 Shutting down game mode..."                                                  │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 03  launchctl remove com.valvesoftware.steam.ipctool 2>/d…                               │
# │     ↳ Remove the specified Steam launchd service if it is loaded; suppress errors when   │
# │ it is absent.                                                                            │
# │ 04  pkill -9 -f "Steam.AppBundle" 2>/dev/null                                            │
# │     ↳ Terminate matching background process(es); errors are intentionally suppressed     │
# │ when no process matches.                                                                 │
# │ 05  pkill -9 -f "ipcserver" 2>/dev/null                                                  │
# │     ↳ Terminate matching background process(es); errors are intentionally suppressed     │
# │ when no process matches.                                                                 │
# │ 06  pkill -9 -f "wine" 2>/dev/null                                                       │
# │     ↳ Terminate matching background process(es); errors are intentionally suppressed     │
# │ when no process matches.                                                                 │
# │ 07  pkill -9 -f "winedevice" 2>/dev/null                                                 │
# │     ↳ Terminate matching background process(es); errors are intentionally suppressed     │
# │ when no process matches.                                                                 │
# │ 08  echo "✔ Steam and Wine killed! Your Mac is free!"                                    │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 09  uptime                                                                               │
# │     ↳ Print the Mac’s uptime and load averages after shutting down game-related          │
# │ processes.                                                                               │
# │ 10  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  pomo                                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Pomodoro work timer — Runs ~/.pomodoro.sh in its normal work-session mode.               │
# │ Usage: pomo                                                                              │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  pomo                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias pomo='bash ~/.pomodoro.sh'                                                     │
# │     ↳ Create the pomo shortcut so typing it expands to 'bash ~/.pomodoro.sh'.            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias pomo='bash ~/.pomodoro.sh'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  pomobreak                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Pomodoro break timer — Runs ~/.pomodoro.sh with the `break` argument.                    │
# │ Usage: pomobreak                                                                         │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  pomobreak                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias pomobreak='bash ~/.pomodoro.sh break'                                          │
# │     ↳ Create the pomobreak shortcut so typing it expands to 'bash ~/.pomodoro.sh         │
# │ break'.                                                                                  │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias pomobreak='bash ~/.pomodoro.sh break'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  devstart                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Start dev environment — Runs the custom ~/.devstart.sh environment startup script.       │
# │ Usage: devstart                                                                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  devstart                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias devstart='bash ~/.devstart.sh'                                                 │
# │     ↳ Create the devstart shortcut so typing it expands to 'bash ~/.devstart.sh'.        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias devstart='bash ~/.devstart.sh'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  devstop                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Stop dev environment — Runs the custom ~/.devstop.sh environment shutdown script.        │
# │ Usage: devstop                                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  devstop                                                                   │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias devstop='bash ~/.devstop.sh'                                                   │
# │     ↳ Create the devstop shortcut so typing it expands to 'bash ~/.devstop.sh'.          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias devstop='bash ~/.devstop.sh'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  gw                                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Git helper — Launches the custom ~/.git_helper.sh workflow.                              │
# │ Usage: gw                                                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  gw                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias gw='bash ~/.git_helper.sh'                                                     │
# │     ↳ Create the gw shortcut so typing it expands to 'bash ~/.git_helper.sh'.            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias gw='bash ~/.git_helper.sh'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  apps                                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ List applications — Shows a one-level eza tree of /Applications.                         │
# │ Usage: apps                                                                              │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  apps                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias apps="eza -TL 1 /Applications"                                                 │
# │     ↳ Create the apps shortcut so typing it expands to "eza -TL 1 /Applications".        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias apps="eza -TL 1 /Applications"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  CUSTOM PROMPT                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Load the separate ~/.custom_prompt.zsh file that owns the colored path/prompt            │
# │ presentation.                                                                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  CUSTOM PROMPT                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  source ~/.custom_prompt.zsh                                                          │
# │     ↳ Load the custom prompt configuration from ~/.custom_prompt.zsh.                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

source ~/.custom_prompt.zsh

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  dash                                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Terminal dashboard — Runs the custom ~/.dashboard.sh terminal dashboard.                 │
# │ Usage: dash                                                                              │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  dash                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias dash='bash ~/.dashboard.sh'                                                    │
# │     ↳ Create the dash shortcut so typing it expands to 'bash ~/.dashboard.sh'.           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias dash='bash ~/.dashboard.sh'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  ollamastart                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Start Ollama — Runs the custom ~/.ollama_start.sh startup script.                        │
# │ Usage: ollamastart                                                                       │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  ollamastart                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias ollamastart='bash ~/.ollama_start.sh'                                          │
# │     ↳ Create the ollamastart shortcut so typing it expands to 'bash                      │
# │ ~/.ollama_start.sh'.                                                                     │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias ollamastart='bash ~/.ollama_start.sh'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  ollamastop                                                                     │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Stop Ollama — Stops processes named ollama using pkill.                                  │
# │ Usage: ollamastop                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  ollamastop                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias ollamastop='pkill ollama'                                                      │
# │     ↳ Create the ollamastop shortcut so typing it expands to 'pkill ollama'.             │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias ollamastop='pkill ollama'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  killtandem                                                                     │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Kill Tandem ports — Force-kills processes currently listening on ports 1420 and 1421.    │
# │ Usage: killtandem                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  killtandem                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias killtandem='kill -9 $(lsof -ti :1420) 2>/dev/nu…                               │
# │     ↳ Create the killtandem shortcut so typing it expands to 'kill -9 $(lsof -ti         │
# │ :1420) 2>/dev/null; kill -9 $(lsof -ti :1421) 2>/dev/null'.                              │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias killtandem='kill -9 $(lsof -ti :1420) 2>/dev/null; kill -9 $(lsof -ti :1421) 2>/dev/null'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  tandemclean                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Tandem cleanup — legacy — Kills ports 1420/1421 and Vite processes.                      │
# │ Usage: tandemclean                                                                       │
# │ Note: This alias is immediately overridden by the more comprehensive definition below.   │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  tandemclean                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias tandemclean='kill -9 $(lsof -tiTCP:1420) 2>/dev…                               │
# │     ↳ Create the tandemclean shortcut so typing it expands to 'kill -9 $(lsof            │
# │ -tiTCP:1420) 2>/dev/null; kill -9 $(lsof -tiTCP:1421) 2>/dev/null; pkill -f vite         │
# │ 2>/dev/null'.                                                                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias tandemclean='kill -9 $(lsof -tiTCP:1420) 2>/dev/null; kill -9 $(lsof -tiTCP:1421) 2>/dev/null; pkill -f vite 2>/dev/null'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  tandemclean                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Tandem cleanup — effective — Kills Tandem ports plus Vite, cargo/Tandem debug processes  │
# │ and related caffeinate processes.                                                        │
# │ Usage: tandemclean                                                                       │
# │ Note: This second alias is the effective tandemclean command.                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  tandemclean                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias tandemclean='kill -9 $(lsof -tiTCP:1420) 2>/dev…                               │
# │     ↳ Create the tandemclean shortcut so typing it expands to 'kill -9 $(lsof            │
# │ -tiTCP:1420) 2>/dev/null; kill -9 $(lsof -tiTCP:1421) 2>/dev/null; pkill -f vite         │
# │ 2>/dev/null; pkill -f "cargo  run" 2>/dev/null; pkill -f "cargo run" 2>/dev/null;        │
# │ pkill -f "target/debug/tandem" 2>/dev/null; pkill -f "caffeinate -i" 2>/dev/null;        │
# │ pkill -f "caffeinate -i -w" 2>/dev/null'.                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias tandemclean='kill -9 $(lsof -tiTCP:1420) 2>/dev/null; kill -9 $(lsof -tiTCP:1421) 2>/dev/null; pkill -f vite 2>/dev/null; pkill -f "cargo  run" 2>/dev/null; pkill -f "cargo run" 2>/dev/null; pkill -f "target/debug/tandem" 2>/dev/null; pkill -f "caffeinate -i" 2>/dev/null; pkill -f "caffeinate -i -w" 2>/dev/null'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  ranger                                                                         │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Ranger + directory handoff — Opens Ranger, stores the selected exit directory and        │
# │ changes the parent shell into that directory afterward.                                  │
# │ Usage: ranger                                                                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  ranger                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias ranger='ranger --choosedir=$HOME/.rangerdir; cd…                               │
# │     ↳ Create the ranger shortcut so typing it expands to 'ranger                         │
# │ --choosedir=$HOME/.rangerdir; cd "$(cat $HOME/.rangerdir)"'.                             │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias ranger='ranger --choosedir=$HOME/.rangerdir; cd "$(cat $HOME/.rangerdir)"'

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 04  /  PROJECT AUTOMATION                                                                ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ Deployment and Git workflows for ThoughtForge and Nth Taste, plus a general-purpose      ║
# ║ repository push helper.                                                                  ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  thoughtforge-deploy                                                         │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ ThoughtForge blueprint deploy — Extracts a Blueprint drop, maps known task/docs files    │
# │ into ThoughtForge, cleans the drop, then stages, commits and pushes delivered files.     │
# │ Usage: thoughtforge-deploy [zip-path]                                                    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  thoughtforge-deploy                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Blueprint ZIP / loose files                                                              │
# │           │                                                                              │
# │           ├─ ZIP exists → extract to ~/Downloads/blueprint-drop                          │
# │           └─ no ZIP     → inspect loose files in ~/Downloads                             │
# │                           │                                                              │
# │                           ▼                                                              │
# │               map known files into ThoughtForge                                          │
# │                           │                                                              │
# │                           ▼                                                              │
# │                  clean temporary drop files                                              │
# │                           │                                                              │
# │               staged files available?                                                    │
# │                     ├─ no  → finish                                                      │
# │                     └─ yes → git add → commit → push main                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  thoughtforge-deploy                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  thoughtforge-deploy() {                                                              │
# │     ↳ Begin the thoughtforge-deploy function definition; commands inside this block      │
# │ run when thoughtforge-deploy is invoked.                                                 │
# │ 02  local BASE=~/Documents/Ebi-Workspace/craftlane/web-ap…                               │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ BASE=~/Documents/Ebi-Workspace/craftlane/web-apps/thoughtforge.                          │
# │ 03  local DL=~/Downloads                                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: DL=~/Downloads.            │
# │ 04  local ZIP="$DL/blueprint-drop.zip"                                                   │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ ZIP="$DL/blueprint-drop.zip".                                                            │
# │ 05  local EXTRACT_DIR="$DL/blueprint-drop"                                               │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ EXTRACT_DIR="$DL/blueprint-drop".                                                        │
# │ 06  local -A FILES=(                                                                     │
# │     ↳ Start the FILES array; subsequent entries belong to this collection until the      │
# │ closing parenthesis.                                                                     │
# │ 07  document-service-TASK.md   services/document-service/…                               │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 08  character-service-TASK.md  services/character-service…                               │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 09  project-service-TASK.md    services/project-service/T…                               │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 10  agent-service-TASK.md      services/agent-service/TAS…                               │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 11  search-service-TASK.md     services/search-service/TA…                               │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 12  assistant-service-TASK.md  services/assistant-service…                               │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 13  frontend-TASK.md           frontend/TASK.md                                          │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 14  flutter-app-TASK.md        flutter-app/TASK.md                                       │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 15  BLUEPRINT_LOG.md           BLUEPRINT_LOG.md                                          │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 16  AGENTS.md                  AGENTS.md                                                 │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 17  CLAUDE.md                  CLAUDE.md                                                 │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 18  AI_WORKFLOW.md             AI_WORKFLOW.md                                            │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 19  AI_INDEX.md                AI_INDEX.md                                               │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 20  AI_INDEX_PATCH.md          AI_INDEX_PATCH.md                                         │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 21  SECURITY_REPORT.md         SECURITY_REPORT.md                                        │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 22  README.md                  README.md                                                 │
# │     ↳ Map this source filename to its destination path in the project repository.        │
# │ 23  )                                                                                    │
# │     ↳ Close the current array definition.                                                │
# │ 24  local PURPLE='\033[0;35m'                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: PURPLE='\033[0;35m'.       │
# │ 25  local CYAN='\033[0;36m'                                                              │
# │     ↳ Declare function-local variable(s) for this invocation: CYAN='\033[0;36m'.         │
# │ 26  local GREEN='\033[0;32m'                                                             │
# │     ↳ Declare function-local variable(s) for this invocation: GREEN='\033[0;32m'.        │
# │ 27  local YELLOW='\033[0;33m'                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: YELLOW='\033[0;33m'.       │
# │ 28  local RED='\033[0;31m'                                                               │
# │     ↳ Declare function-local variable(s) for this invocation: RED='\033[0;31m'.          │
# │ 29  local DIM='\033[2m'                                                                  │
# │     ↳ Declare function-local variable(s) for this invocation: DIM='\033[2m'.             │
# │ 30  local BOLD='\033[1m'                                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: BOLD='\033[1m'.            │
# │ 31  local RESET='\033[0m'                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: RESET='\033[0m'.           │
# │ 32  _div()  { printf "  ${DIM}───────────────────────────…                               │
# │     ↳ Begin the _div function definition; commands inside this block run when _div is    │
# │ invoked.                                                                                 │
# │ 33  _hdiv() { printf "  ${DIM}═══════════════════════════…                               │
# │     ↳ Begin the _hdiv function definition; commands inside this block run when _hdiv     │
# │ is invoked.                                                                              │
# │ 34  _spin() {                                                                            │
# │     ↳ Begin the _spin function definition; commands inside this block run when _spin     │
# │ is invoked.                                                                              │
# │ 35  local msg="$1"; shift                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: msg="$1"; shift.           │
# │ 36  local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')                               │
# │     ↳ Declare function-local variable(s) for this invocation: frames=('⠋' '⠙' '⠹' '⠸'    │
# │ '⠼' '⠴' '⠦' '⠧' '⠇' '⠏').                                                                │
# │ 37  local i=0                                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: i=0.                       │
# │ 38  "$@" &                                                                               │
# │     ↳ Launch the command passed to the spinner helper as a background process.           │
# │ 39  local pid=$!                                                                         │
# │     ↳ Declare function-local variable(s) for this invocation: pid=$!.                    │
# │ 40  while kill -0 $pid 2>/dev/null; do                                                   │
# │     ↳ Repeat the following block while this condition/reader remains active: kill -0     │
# │ $pid 2>/dev/null.                                                                        │
# │ 41  printf "\r  ${CYAN}${frames[$((i % 10))]}${RESET}  ${…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 42  ((i++))                                                                              │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 43  sleep 0.08                                                                           │
# │     ↳ Pause briefly before the next status check/update.                                 │
# │ 44  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 45  wait $pid 2>/dev/null                                                                │
# │     ↳ Wait for the background process to finish and collect its exit status.             │
# │ 46  printf "\r\033[K"                                                                    │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 47  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 48  [[ -n "$1" ]] && ZIP="$1"                                                            │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# │ 49  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 50  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 51  printf "  ${BOLD}${PURPLE}🏗  Mr. Blueprint's Deploy P…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 52  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 53  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 54  if [[ -f "$ZIP" ]]; then                                                             │
# │     ↳ Test this condition before entering the guarded block: [[ -f "$ZIP" ]].            │
# │ 55  _spin "Unrolling blueprints..." unzip -o "$ZIP" -d "$…                               │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 56  printf "  ${GREEN}▸${RESET}  Blueprints unrolled\n"                                  │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 57  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 58  printf "  ${YELLOW}▸${RESET}  No zip — checking Downl…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 59  EXTRACT_DIR="$DL"                                                                    │
# │     ↳ Assign EXTRACT_DIR the value/expression "$DL" for later use in this block.         │
# │ 60  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 61  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 62  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 63  printf "  ${BOLD}${CYAN}📬  Delivering to the crew${RE…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 64  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 65  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 66  local moved=0 skipped=0                                                              │
# │     ↳ Declare function-local variable(s) for this invocation: moved=0 skipped=0.         │
# │ 67  local -a staged=()                                                                   │
# │     ↳ Declare function-local variable(s) for this invocation: -a staged=().              │
# │ 68  for src dest in ${(kv)FILES}; do                                                     │
# │     ↳ Iterate over src dest in ${(kv)FILES} and run the following block for each item.   │
# │ 69  if [[ -f "$EXTRACT_DIR/$src" ]]; then                                                │
# │     ↳ Test this condition before entering the guarded block: [[ -f "$EXTRACT_DIR/$src"   │
# │ ]].                                                                                      │
# │ 70  mkdir -p "$BASE/$(dirname "$dest")" 2>/dev/null                                      │
# │     ↳ Create the required destination directory path, including any missing parent       │
# │ directories.                                                                             │
# │ 71  cp "$EXTRACT_DIR/$src" "$BASE/$dest" 2>/dev/null                                     │
# │     ↳ Copy the selected file into its destination path; suppress routine command         │
# │ noise.                                                                                   │
# │ 72  if [[ $? -eq 0 ]]; then                                                              │
# │     ↳ Test this condition before entering the guarded block: [[ $? -eq 0 ]].             │
# │ 73  printf "  ${GREEN}✦${RESET}  ${BOLD}%-36s${RESET}  ${…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 74  staged+=("$dest")                                                                    │
# │     ↳ Append this value to the Zsh array so it can be processed later.                   │
# │ 75  ((moved++))                                                                          │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 76  rm -f "$EXTRACT_DIR/$src" 2>/dev/null                                                │
# │     ↳ Remove this file without prompting and without erroring when it is already         │
# │ absent.                                                                                  │
# │ 77  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 78  printf "  ${RED}✗${RESET}  ${BOLD}%-36s${RESET}  ${RE…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 79  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 80  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 81  printf "  ${DIM}◌  %-36s not in the bag${RESET}\n" "$…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 82  ((skipped++))                                                                        │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 83  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 84  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 85  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 86  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 87  printf "  ${GREEN}✦ %d delivered${RESET}   ${DIM}◌ %d…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 88  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 89  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 90  printf "  ${BOLD}${PURPLE}🧹  Shredding the evidence${…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 91  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 92  local cleaned=0                                                                      │
# │     ↳ Declare function-local variable(s) for this invocation: cleaned=0.                 │
# │ 93  if [[ -d "$EXTRACT_DIR" && "$EXTRACT_DIR" != "$DL" ]]…                               │
# │     ↳ Test this condition before entering the guarded block: [[ -d "$EXTRACT_DIR" &&     │
# │ "$EXTRACT_DIR" != "$DL" ]].                                                              │
# │ 94  rm -rf "$EXTRACT_DIR" 2>/dev/null                                                    │
# │     ↳ Recursively remove this temporary directory tree; suppress errors if it is         │
# │ already absent.                                                                          │
# │ 95  printf "  ${GREEN}✦${RESET}  ${DIM}Extracted folder —…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 96  ((cleaned++))                                                                        │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 97  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 98  if [[ -f "$ZIP" ]]; then                                                             │
# │     ↳ Test this condition before entering the guarded block: [[ -f "$ZIP" ]].            │
# │ 99  rm -f "$ZIP" 2>/dev/null                                                             │
# │     ↳ Remove this file without prompting and without erroring when it is already         │
# │ absent.                                                                                  │
# │ 100  printf "  ${GREEN}✦${RESET}  ${DIM}blueprint-drop.zip…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 101  ((cleaned++))                                                                       │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 102  fi                                                                                  │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 103  for src in ${(k)FILES}; do                                                          │
# │     ↳ Iterate over src in ${(k)FILES} and run the following block for each item.         │
# │ 104  if [[ -f "$DL/$src" ]]; then                                                        │
# │     ↳ Test this condition before entering the guarded block: [[ -f "$DL/$src" ]].        │
# │ 105  rm -f "$DL/$src" 2>/dev/null                                                        │
# │     ↳ Remove this file without prompting and without erroring when it is already         │
# │ absent.                                                                                  │
# │ 106  printf "  ${GREEN}✦${RESET}  ${DIM}${src} — gone${RES…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 107  ((cleaned++))                                                                       │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 108  fi                                                                                  │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 109  done                                                                                │
# │     ↳ End the current loop.                                                              │
# │ 110  [[ $cleaned -eq 0 ]] && printf "  ${DIM}◌  Nothing to…                              │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# │ 111  if [[ ${#staged[@]} -gt 0 ]]; then                                                  │
# │     ↳ Test this condition before entering the guarded block: [[ ${#staged[@]} -gt 0      │
# │ ]].                                                                                      │
# │ 112  echo ""                                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 113  _div                                                                                │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 114  printf "  ${BOLD}${CYAN}🚀  Sending to the repo${RESET…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 115  _div                                                                                │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 116  echo ""                                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 117  _spin "Staging..." git -C "$BASE" add "${staged[@]}" …                              │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 118  printf "  ${GREEN}✦${RESET}  ${DIM}Staged${RESET}\n"                                │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 119  _spin "Committing..." git -C "$BASE" commit -m "🤖 Mr.…                              │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 120  printf "  ${GREEN}✦${RESET}  ${DIM}Committed${RESET}\…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 121  _spin "Pushing to main..." git -C "$BASE" push origin…                              │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 122  local push_status=$?                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: push_status=$?.            │
# │ 123  if [[ $push_status -eq 0 ]]; then                                                   │
# │     ↳ Test this condition before entering the guarded block: [[ $push_status -eq 0 ]].   │
# │ 124  printf "  ${GREEN}✦${RESET}  ${DIM}Pushed to main${RE…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 125  echo ""                                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 126  _hdiv                                                                               │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 127  printf "  ${BOLD}${GREEN}🎯  The crew has their orders…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 128  _hdiv                                                                               │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 129  else                                                                                │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 130  printf "  ${RED}✗  Push failed — check the repo${RESE…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 131  fi                                                                                  │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 132  else                                                                                │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 133  echo ""                                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 134  printf "  ${DIM}◌  Nothing staged — no push needed${R…                              │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 135  fi                                                                                  │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 136  echo ""                                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 137  }                                                                                   │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  gp                                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Git push assistant — Shows repo changes, prompts for a commit message, stages            │
# │ everything, commits and pushes the current branch to origin.                             │
# │ Usage: gp                                                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  gp                                                                              │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ gp                                                                                       │
# │  │                                                                                       │
# │  ├─ git changes? ── no → report clean tree → return                                      │
# │  │                                                                                       │
# │  ├─ show changed files                                                                   │
# │  ├─ ask for commit message (blank → “✦ update”)                                          │
# │  ├─ git add -A                                                                           │
# │  ├─ git commit                                                                           │
# │  └─ git push current branch → success / failure message                                  │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  gp                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  gp() {                                                                               │
# │     ↳ Begin the gp function definition; commands inside this block run when gp is        │
# │ invoked.                                                                                 │
# │ 02  local PURPLE='\033[0;35m'                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: PURPLE='\033[0;35m'.       │
# │ 03  local CYAN='\033[0;36m'                                                              │
# │     ↳ Declare function-local variable(s) for this invocation: CYAN='\033[0;36m'.         │
# │ 04  local GREEN='\033[0;32m'                                                             │
# │     ↳ Declare function-local variable(s) for this invocation: GREEN='\033[0;32m'.        │
# │ 05  local RED='\033[0;31m'                                                               │
# │     ↳ Declare function-local variable(s) for this invocation: RED='\033[0;31m'.          │
# │ 06  local DIM='\033[2m'                                                                  │
# │     ↳ Declare function-local variable(s) for this invocation: DIM='\033[2m'.             │
# │ 07  local BOLD='\033[1m'                                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: BOLD='\033[1m'.            │
# │ 08  local RESET='\033[0m'                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: RESET='\033[0m'.           │
# │ 09  _div()  { printf "  ${DIM}───────────────────────────…                               │
# │     ↳ Begin the _div function definition; commands inside this block run when _div is    │
# │ invoked.                                                                                 │
# │ 10  _hdiv() { printf "  ${DIM}═══════════════════════════…                               │
# │     ↳ Begin the _hdiv function definition; commands inside this block run when _hdiv     │
# │ is invoked.                                                                              │
# │ 11  _spin() {                                                                            │
# │     ↳ Begin the _spin function definition; commands inside this block run when _spin     │
# │ is invoked.                                                                              │
# │ 12  local msg="$1"; shift                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: msg="$1"; shift.           │
# │ 13  local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')                               │
# │     ↳ Declare function-local variable(s) for this invocation: frames=('⠋' '⠙' '⠹' '⠸'    │
# │ '⠼' '⠴' '⠦' '⠧' '⠇' '⠏').                                                                │
# │ 14  local i=0                                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: i=0.                       │
# │ 15  "$@" &                                                                               │
# │     ↳ Launch the command passed to the spinner helper as a background process.           │
# │ 16  local pid=$!                                                                         │
# │     ↳ Declare function-local variable(s) for this invocation: pid=$!.                    │
# │ 17  while kill -0 $pid 2>/dev/null; do                                                   │
# │     ↳ Repeat the following block while this condition/reader remains active: kill -0     │
# │ $pid 2>/dev/null.                                                                        │
# │ 18  printf "\r  ${CYAN}${frames[$((i % 10))]}${RESET}  ${…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 19  ((i++))                                                                              │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 20  sleep 0.08                                                                           │
# │     ↳ Pause briefly before the next status check/update.                                 │
# │ 21  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 22  wait $pid 2>/dev/null                                                                │
# │     ↳ Wait for the background process to finish and collect its exit status.             │
# │ 23  printf "\r\033[K"                                                                    │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 24  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 25  if [[ -z "$(git status --porcelain)" ]]; then                                        │
# │     ↳ Test this condition before entering the guarded block: [[ -z "$(git status         │
# │ --porcelain)" ]].                                                                        │
# │ 26  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 27  printf "  ${DIM}◌  Nothing to commit — working tree c…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 28  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 29  return 0                                                                             │
# │     ↳ Exit the current function immediately with status 0.                               │
# │ 30  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 31  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 32  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 33  printf "  ${BOLD}${CYAN}⬆  Git Push${RESET}   ${DIM}$…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 34  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 35  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 36  printf "  ${BOLD}Changes:${RESET}\n"                                                 │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 37  git status --porcelain | sed 's/^/    /'                                             │
# │     ↳ Read Git status in machine-friendly porcelain format so the script can detect      │
# │ and display changed files reliably.                                                      │
# │ 38  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 39  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 40  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 41  printf "  ${BOLD}Commit message${RESET} ${DIM}(blank …                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 42  read -r MSG                                                                          │
# │     ↳ Read one line of user input literally, without interpreting backslashes as         │
# │ escapes.                                                                                 │
# │ 43  [[ -z "$MSG" ]] && MSG="✦ update"                                                    │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# │ 44  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 45  _spin "Staging..." git add -A                                                        │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 46  printf "  ${GREEN}✦${RESET}  ${DIM}Staged. Mr. Reposi…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 47  _spin "Committing..." git commit -m "$MSG"                                           │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 48  printf "  ${GREEN}✦${RESET}  ${DIM}Committed: \"$MSG\…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 49  _spin "Pushing to main..." git push origin "$(git bra…                               │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 50  local push_status=$?                                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: push_status=$?.            │
# │ 51  if [[ $push_status -eq 0 ]]; then                                                    │
# │     ↳ Test this condition before entering the guarded block: [[ $push_status -eq 0 ]].   │
# │ 52  printf "  ${GREEN}✦${RESET}  ${DIM}Pushed to main. Mr…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 53  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 54  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 55  printf "  ${BOLD}${GREEN}🎯  Shipped. The repo has it.…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 56  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 57  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 58  printf "  ${RED}✗  Push failed — check the repo${RESE…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 59  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 60  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 61  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  nthtaste-deploy                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Nth Taste deploy — Extracts ~/Downloads/Nthtaste.zip, mirrors every file into the Nth    │
# │ Taste app repo, removes the drop, then commits and pushes.                               │
# │ Usage: nthtaste-deploy                                                                   │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  nthtaste-deploy                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Nthtaste.zip                                                                             │
# │      │                                                                                   │
# │      ├─ missing → explain required drop format → return                                  │
# │      │                                                                                   │
# │      ▼                                                                                   │
# │    extract                                                                               │
# │      │                                                                                   │
# │      ├─ nested Nthtaste/ folder? → flatten one level                                     │
# │      ▼                                                                                   │
# │  mirror every extracted file into the repo                                               │
# │      │                                                                                   │
# │      ▼                                                                                   │
# │  remove extracted folder + ZIP                                                           │
# │      │                                                                                   │
# │      └─ files delivered? → git add → commit → push main                                  │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  nthtaste-deploy                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  nthtaste-deploy() {                                                                  │
# │     ↳ Begin the nthtaste-deploy function definition; commands inside this block run      │
# │ when nthtaste-deploy is invoked.                                                         │
# │ 02  local BASE=~/workshop/"Nth Taste"/app-merged/app                                     │
# │     ↳ Declare function-local variable(s) for this invocation: BASE=~/workshop/"Nth       │
# │ Taste"/app-merged/app.                                                                   │
# │ 03  local DL=~/Downloads                                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: DL=~/Downloads.            │
# │ 04  local ZIP="$DL/Nthtaste.zip"                                                         │
# │     ↳ Declare function-local variable(s) for this invocation: ZIP="$DL/Nthtaste.zip".    │
# │ 05  local EXTRACT_DIR="$DL/Nthtaste"                                                     │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ EXTRACT_DIR="$DL/Nthtaste".                                                              │
# │ 06  local PURPLE='\033[0;35m'                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: PURPLE='\033[0;35m'.       │
# │ 07  local CYAN='\033[0;36m'                                                              │
# │     ↳ Declare function-local variable(s) for this invocation: CYAN='\033[0;36m'.         │
# │ 08  local GREEN='\033[0;32m'                                                             │
# │     ↳ Declare function-local variable(s) for this invocation: GREEN='\033[0;32m'.        │
# │ 09  local YELLOW='\033[0;33m'                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: YELLOW='\033[0;33m'.       │
# │ 10  local RED='\033[0;31m'                                                               │
# │     ↳ Declare function-local variable(s) for this invocation: RED='\033[0;31m'.          │
# │ 11  local DIM='\033[2m'                                                                  │
# │     ↳ Declare function-local variable(s) for this invocation: DIM='\033[2m'.             │
# │ 12  local BOLD='\033[1m'                                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: BOLD='\033[1m'.            │
# │ 13  local RESET='\033[0m'                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: RESET='\033[0m'.           │
# │ 14  _div()  { printf "  ${DIM}───────────────────────────…                               │
# │     ↳ Begin the _div function definition; commands inside this block run when _div is    │
# │ invoked.                                                                                 │
# │ 15  _hdiv() { printf "  ${DIM}═══════════════════════════…                               │
# │     ↳ Begin the _hdiv function definition; commands inside this block run when _hdiv     │
# │ is invoked.                                                                              │
# │ 16  _spin() {                                                                            │
# │     ↳ Begin the _spin function definition; commands inside this block run when _spin     │
# │ is invoked.                                                                              │
# │ 17  local msg="$1"; shift                                                                │
# │     ↳ Declare function-local variable(s) for this invocation: msg="$1"; shift.           │
# │ 18  local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')                               │
# │     ↳ Declare function-local variable(s) for this invocation: frames=('⠋' '⠙' '⠹' '⠸'    │
# │ '⠼' '⠴' '⠦' '⠧' '⠇' '⠏').                                                                │
# │ 19  local i=0                                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: i=0.                       │
# │ 20  "$@" &                                                                               │
# │     ↳ Launch the command passed to the spinner helper as a background process.           │
# │ 21  local pid=$!                                                                         │
# │     ↳ Declare function-local variable(s) for this invocation: pid=$!.                    │
# │ 22  while kill -0 $pid 2>/dev/null; do                                                   │
# │     ↳ Repeat the following block while this condition/reader remains active: kill -0     │
# │ $pid 2>/dev/null.                                                                        │
# │ 23  printf "\r  ${CYAN}${frames[$((i % 10))]}${RESET}  ${…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 24  ((i++))                                                                              │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 25  sleep 0.08                                                                           │
# │     ↳ Pause briefly before the next status check/update.                                 │
# │ 26  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 27  wait $pid 2>/dev/null                                                                │
# │     ↳ Wait for the background process to finish and collect its exit status.             │
# │ 28  printf "\r\033[K"                                                                    │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 29  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 30  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 31  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 32  printf "  ${BOLD}${PURPLE}🥙  Nth Taste Deploy Pipelin…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 33  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 34  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 35  if [[ ! -f "$ZIP" ]]; then                                                           │
# │     ↳ Test this condition before entering the guarded block: [[ ! -f "$ZIP" ]].          │
# │ 36  printf "  ${RED}✗  No Nthtaste.zip found in Downloads…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 37  printf "  ${DIM}◌  Zip up your files with the destina…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 38  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 39  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 40  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 41  _spin "Unwrapping the drop..." unzip -o "$ZIP" -d "$E…                               │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 42  printf "  ${GREEN}▸${RESET}  Drop unwrapped\n"                                       │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 43  if [[ -d "$EXTRACT_DIR/Nthtaste" ]]; then                                            │
# │     ↳ Test this condition before entering the guarded block: [[ -d                       │
# │ "$EXTRACT_DIR/Nthtaste" ]].                                                              │
# │ 44  EXTRACT_DIR="$EXTRACT_DIR/Nthtaste"                                                  │
# │     ↳ Assign EXTRACT_DIR the value/expression "$EXTRACT_DIR/Nthtaste" for later use in   │
# │ this block.                                                                              │
# │ 45  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 46  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 47  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 48  printf "  ${BOLD}${CYAN}📬  Mirroring into the repo${R…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 49  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 50  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 51  local moved=0                                                                        │
# │     ↳ Declare function-local variable(s) for this invocation: moved=0.                   │
# │ 52  local -a staged=()                                                                   │
# │     ↳ Declare function-local variable(s) for this invocation: -a staged=().              │
# │ 53  while IFS= read -r -d '' file; do                                                    │
# │     ↳ Repeat the following block while this condition/reader remains active: IFS= read   │
# │ -r -d '' file.                                                                           │
# │ 54  local rel="${file#$EXTRACT_DIR/}"                                                    │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ rel="${file#$EXTRACT_DIR/}".                                                             │
# │ 55  mkdir -p "$BASE/$(dirname "$rel")" 2>/dev/null                                       │
# │     ↳ Create the required destination directory path, including any missing parent       │
# │ directories.                                                                             │
# │ 56  cp "$file" "$BASE/$rel" 2>/dev/null                                                  │
# │     ↳ Copy the selected file into its destination path; suppress routine command         │
# │ noise.                                                                                   │
# │ 57  if [[ $? -eq 0 ]]; then                                                              │
# │     ↳ Test this condition before entering the guarded block: [[ $? -eq 0 ]].             │
# │ 58  printf "  ${GREEN}✦${RESET}  ${BOLD}%-40s${RESET}\n" …                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 59  staged+=("$rel")                                                                     │
# │     ↳ Append this value to the Zsh array so it can be processed later.                   │
# │ 60  ((moved++))                                                                          │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 61  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 62  printf "  ${RED}✗${RESET}  ${BOLD}%-40s${RESET}  ${RE…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 63  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 64  done < <(find "$EXTRACT_DIR" -type f -print0)                                        │
# │     ↳ Feed null-delimited files from find into the loop, allowing filenames with         │
# │ spaces to be handled safely.                                                             │
# │ 65  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 66  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 67  printf "  ${GREEN}✦ %d delivered${RESET}\n" $moved                                   │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 68  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 69  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 70  printf "  ${BOLD}${PURPLE}🧹  Clearing the counter${RE…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 71  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 72  rm -rf "$DL/Nthtaste" 2>/dev/null                                                    │
# │     ↳ Recursively remove this temporary directory tree; suppress errors if it is         │
# │ already absent.                                                                          │
# │ 73  printf "  ${GREEN}✦${RESET}  ${DIM}Extracted folder —…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 74  rm -f "$ZIP" 2>/dev/null                                                             │
# │     ↳ Remove this file without prompting and without erroring when it is already         │
# │ absent.                                                                                  │
# │ 75  printf "  ${GREEN}✦${RESET}  ${DIM}Nthtaste.zip — gon…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 76  if [[ ${#staged[@]} -gt 0 ]]; then                                                   │
# │     ↳ Test this condition before entering the guarded block: [[ ${#staged[@]} -gt 0      │
# │ ]].                                                                                      │
# │ 77  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 78  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 79  printf "  ${BOLD}${CYAN}🚀  Sending to the repo${RESET…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 80  _div                                                                                 │
# │     ↳ Call the local _div helper to print a thin visual divider in the terminal.         │
# │ 81  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 82  _spin "Staging..." git -C "$BASE" add "${staged[@]}" …                               │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 83  printf "  ${GREEN}✦${RESET}  ${DIM}Staged${RESET}\n"                                 │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 84  _spin "Committing..." git -C "$BASE" commit -m "🥙 Arc…                               │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 85  printf "  ${GREEN}✦${RESET}  ${DIM}Committed${RESET}\…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 86  _spin "Pushing to main..." git -C "$BASE" push origin…                               │
# │     ↳ Run the specified command through the local spinner helper so progress is          │
# │ animated while output is suppressed or minimized.                                        │
# │ 87  local push_status=$?                                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: push_status=$?.            │
# │ 88  if [[ $push_status -eq 0 ]]; then                                                    │
# │     ↳ Test this condition before entering the guarded block: [[ $push_status -eq 0 ]].   │
# │ 89  printf "  ${GREEN}✦${RESET}  ${DIM}Pushed to main${RE…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 90  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 91  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 92  printf "  ${BOLD}${GREEN}🎯  The crew has their orders…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 93  _hdiv                                                                                │
# │     ↳ Call the local _hdiv helper to print a heavy visual divider in the terminal.       │
# │ 94  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 95  printf "  ${RED}✗  Push failed — check the repo${RESE…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 96  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 97  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 98  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 99  printf "  ${DIM}◌  Nothing staged — no push needed${R…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 100  fi                                                                                  │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 101  echo ""                                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 102  }                                                                                   │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 05  /  REMOTE & AIR SYNDICATE                                                            ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ Direct Qwen serve shortcut, MacBook Air SSH controls and Air Syndicate remote            ║
# ║ lifecycle/status utilities.                                                              ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  qwen-serve                                                                     │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Direct Qwen 3.6 serve — Runs Qwen 3.6 27B from the llama.cpp model cache at 32K context  │
# │ on port 8080 with reasoning disabled.                                                    │
# │ Usage: qwen-serve                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  qwen-serve                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias qwen-serve='LLAMA_CACHE="/Volumes/LLM Library/l…                               │
# │     ↳ Create the qwen-serve shortcut so typing it expands to                             │
# │ 'LLAMA_CACHE="/Volumes/LLM Library/llm-models" llama-server -hf                          │
# │ unsloth/Qwen3.6-27B-GGUF:UD-Q4_K_XL -c 32768 -ngl 99 --jinja --no-mmproj --reasoning     │
# │ off --port 8080'.                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias qwen-serve='LLAMA_CACHE="/Volumes/LLM Library/llm-models" llama-server -hf unsloth/Qwen3.6-27B-GGUF:UD-Q4_K_XL -c 32768 -ngl 99 --jinja --no-mmproj --reasoning off --port 8080'

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  goto                                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Remote host shortcut — Provides named SSH destinations. Currently `air` connects to      │
# │ Ebinezars-MacBook-Air.local.                                                             │
# │ Usage: goto air                                                                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  goto                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  goto() {                                                                             │
# │     ↳ Begin the goto function definition; commands inside this block run when goto is    │
# │ invoked.                                                                                 │
# │ 02  case "$1" in                                                                         │
# │     ↳ Branch on the value of "$1".                                                       │
# │ 03  air) ssh ebi@Ebinezars-MacBook-Air.local ;;                                          │
# │     ↳ Finish this case branch so Zsh does not fall through to the next pattern.          │
# │ 04  *) echo "Usage: goto air" ;;                                                         │
# │     ↳ Finish this case branch so Zsh does not fall through to the next pattern.          │
# │ 05  esac                                                                                 │
# │     ↳ End the current case statement.                                                    │
# │ 06  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

goto() {
  case "$1" in
    air) ssh ebi@Ebinezars-MacBook-Air.local ;;
    *) echo "Usage: goto air" ;;
  esac
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  airstart                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Start Air Syndicate remotely — SSHes to the MacBook Air and runs ~/scripts/start-air-    │
# │ syndicate.sh.                                                                            │
# │ Usage: airstart                                                                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  airstart                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  airstart() {                                                                         │
# │     ↳ Begin the airstart function definition; commands inside this block run when        │
# │ airstart is invoked.                                                                     │
# │ 02  ssh ebi@Ebinezars-MacBook-Air.local '~/scripts/start-…                               │
# │     ↳ Open an SSH connection to the MacBook Air and run the specified remote command.    │
# │ 03  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

airstart() {
  ssh ebi@Ebinezars-MacBook-Air.local '~/scripts/start-air-syndicate.sh'
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  airstatus                                                                   │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Air Syndicate health dashboard — SSHes to the MacBook Air, reports launchctl service     │
# │ state, discovers Cloudflare tunnel URLs and performs frontend/backend HTTP health        │
# │ checks.                                                                                  │
# │ Usage: airstatus                                                                         │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  airstatus                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Local Mac                                                                                │
# │    │ SSH                                                                                 │
# │    ▼                                                                                     │
# │ MacBook Air                                                                              │
# │    ├─ inspect launchctl crew services                                                    │
# │    ├─ read latest Cloudflare frontend/backend URLs                                       │
# │    ├─ HTTP-check backend /api/routes/world                                               │
# │    └─ HTTP-check frontend URL                                                            │
# │             │                                                                            │
# │             ▼                                                                            │
# │       print colored status report                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  airstatus                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  airstatus() {                                                                        │
# │     ↳ Begin the airstatus function definition; commands inside this block run when       │
# │ airstatus is invoked.                                                                    │
# │ 02  ssh ebi@Ebinezars-MacBook-Air.local '                                                │
# │     ↳ Open SSH to the MacBook Air and pass the following quoted block as a remote        │
# │ shell script.                                                                            │
# │ 03  CYAN="\033[1;36m"                                                                    │
# │     ↳ Assign CYAN the value/expression "\033[1;36m" for later use in this block.         │
# │ 04  GREEN="\033[1;32m"                                                                   │
# │     ↳ Assign GREEN the value/expression "\033[1;32m" for later use in this block.        │
# │ 05  RED="\033[1;31m"                                                                     │
# │     ↳ Assign RED the value/expression "\033[1;31m" for later use in this block.          │
# │ 06  YELLOW="\033[1;33m"                                                                  │
# │     ↳ Assign YELLOW the value/expression "\033[1;33m" for later use in this block.       │
# │ 07  BLUE="\033[1;34m"                                                                    │
# │     ↳ Assign BLUE the value/expression "\033[1;34m" for later use in this block.         │
# │ 08  BOLD="\033[1m"                                                                       │
# │     ↳ Assign BOLD the value/expression "\033[1m" for later use in this block.            │
# │ 09  NC="\033[0m"                                                                         │
# │     ↳ Assign NC the value/expression "\033[0m" for later use in this block.              │
# │ 10  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 11  echo -e "${CYAN}✈️  AIR SYNDICATE — STATUS CHECK${NC}"                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 12  echo -e "${CYAN}────────────────────────────────────$…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 13  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 14  echo -e "${BOLD}Crew roster:${NC}"                                                   │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 15  for svc in backend frontend tunnel-backend tunnel-fro…                               │
# │     ↳ Iterate over svc in backend frontend tunnel-backend tunnel-frontend colima         │
# │ dockercompose and run the following block for each item.                                 │
# │ 16  LINE=$(launchctl list | grep "com.airsyndicate.$svc" …                               │
# │     ↳ Assign LINE the value/expression $(launchctl list | grep "com.airsyndicate.$svc"   │
# │ | head -1) for later use in this block.                                                  │
# │ 17  PID=$(echo "$LINE" | awk "{print \$1}")                                              │
# │     ↳ Assign PID the value/expression $(echo "$LINE" | awk "{print \$1}") for later      │
# │ use in this block.                                                                       │
# │ 18  if [ "$PID" != "-" ] && [ -n "$PID" ]; then                                          │
# │     ↳ Test this condition before entering the guarded block: [ "$PID" != "-" ] && [ -n   │
# │ "$PID" ].                                                                                │
# │ 19  printf "  ${GREEN}●${NC} %-20s ${GREEN}running${NC} (…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 20  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 21  printf "  ${RED}●${NC} %-20s ${RED}down${NC}\n" "$svc"                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 22  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 23  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 24  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 25  FRONTEND_URL=$(grep -o "https://[a-zA-Z0-9.-]*tryclou…                               │
# │     ↳ Assign FRONTEND_URL the value/expression $(grep -o                                 │
# │ "https://[a-zA-Z0-9.-]*trycloudflare.com" ~/tunnel-frontend.log | tail -1) for later     │
# │ use in this block.                                                                       │
# │ 26  BACKEND_URL=$(grep -o "https://[a-zA-Z0-9.-]*trycloud…                               │
# │     ↳ Assign BACKEND_URL the value/expression $(grep -o                                  │
# │ "https://[a-zA-Z0-9.-]*trycloudflare.com" ~/tunnel-backend.log | tail -1) for later      │
# │ use in this block.                                                                       │
# │ 27  echo -e "${BOLD}Play URL:${NC}"                                                      │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 28  echo -e "  ${YELLOW}🌍 $FRONTEND_URL${NC}"                                            │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 29  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 30  echo -e "${BOLD}Backend pulse:${NC}"                                                 │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 31  RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --m…                               │
# │     ↳ Assign RESPONSE the value/expression $(curl -s -o /dev/null -w "%{http_code}"      │
# │ --max-time 5 "$BACKEND_URL/api/routes/world") for later use in this block.               │
# │ 32  if [ "$RESPONSE" = "200" ]; then                                                     │
# │     ↳ Test this condition before entering the guarded block: [ "$RESPONSE" = "200" ].    │
# │ 33  echo -e "  ${GREEN}✓ Responding (HTTP 200)${NC}"                                     │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 34  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 35  echo -e "  ${RED}✗ Not responding as expected (HTTP $…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 36  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 37  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 38  echo -e "${BOLD}Frontend pulse:${NC}"                                                │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 39  FRESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --…                               │
# │     ↳ Assign FRESPONSE the value/expression $(curl -s -o /dev/null -w "%{http_code}"     │
# │ --max-time 5 "$FRONTEND_URL") for later use in this block.                               │
# │ 40  if [ "$FRESPONSE" = "307" ] || [ "$FRESPONSE" = "200"…                               │
# │     ↳ Test this condition before entering the guarded block: [ "$FRESPONSE" = "307" ]    │
# │ || [ "$FRESPONSE" = "200" ].                                                             │
# │ 41  echo -e "  ${GREEN}✓ Responding (HTTP $FRESPONSE)${NC…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 42  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 43  echo -e "  ${RED}✗ Not responding as expected (HTTP $…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 44  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 45  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 46  echo -e "${CYAN}────────────────────────────────────$…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 47  '                                                                                    │
# │     ↳ Close the quoted remote script; SSH executes everything collected above on the     │
# │ MacBook Air.                                                                             │
# │ 48  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  movetask                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Move Air Syndicate task — Moves ~/Downloads/TASK.md into the Air Syndicate project and   │
# │ prints confirmation.                                                                     │
# │ Usage: movetask                                                                          │
# │ Note: Legacy definition 1 of 2; an identical definition appears immediately afterward    │
# │ and wins.                                                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  movetask                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  movetask() {                                                                         │
# │     ↳ Begin the movetask function definition; commands inside this block run when        │
# │ movetask is invoked.                                                                     │
# │ 02  mv ~/Downloads/TASK.md /Users/ebi/Workshop/craftlane/…                               │
# │     ↳ Move/rename the specified file to the project destination.                         │
# │ 03  echo "✅ TASK.md moved to air-syndicate"                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 04  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

movetask() {
  mv ~/Downloads/TASK.md /Users/ebi/Workshop/craftlane/games/air-syndicate/TASK.md
  echo "✅ TASK.md moved to air-syndicate"
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  movetask                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Move Air Syndicate task — Moves ~/Downloads/TASK.md into the Air Syndicate project and   │
# │ prints confirmation.                                                                     │
# │ Usage: movetask                                                                          │
# │ Note: Effective definition 2 of 2; identical to the earlier definition.                  │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  movetask                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  movetask() {                                                                         │
# │     ↳ Begin the movetask function definition; commands inside this block run when        │
# │ movetask is invoked.                                                                     │
# │ 02  mv ~/Downloads/TASK.md /Users/ebi/Workshop/craftlane/…                               │
# │     ↳ Move/rename the specified file to the project destination.                         │
# │ 03  echo "✅ TASK.md moved to air-syndicate"                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 04  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

movetask() {
  mv ~/Downloads/TASK.md /Users/ebi/Workshop/craftlane/games/air-syndicate/TASK.md
  echo "✅ TASK.md moved to air-syndicate"
}

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 06  /  MACOS & CREATIVE UTILITIES                                                        ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ Sleep control, ComfyUI environment helpers and Finder hidden-file visibility controls.   ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  stay_awake                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Disable system sleep — Prints a random status message then uses `sudo pmset -a           │
# │ disablesleep 1` to prevent macOS system sleep.                                           │
# │ Usage: stay_awake                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  stay_awake                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  stay_awake() {                                                                       │
# │     ↳ Begin the stay_awake function definition; commands inside this block run when      │
# │ stay_awake is invoked.                                                                   │
# │ 02  echo "${_stay_awake_msgs[$((RANDOM % ${#_stay_awake_m…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 03  sudo pmset -a disablesleep 1                                                         │
# │     ↳ Use macOS pmset with administrator privileges to disable system sleep on all       │
# │ power profiles.                                                                          │
# │ 04  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

stay_awake() {
    echo "${_stay_awake_msgs[$((RANDOM % ${#_stay_awake_msgs[@]} + 1))]}"
    sudo pmset -a disablesleep 1
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  let_sleep                                                                   │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Restore system sleep — Prints a random status message then re-enables normal macOS sleep │
# │ with `sudo pmset -a disablesleep 0`.                                                     │
# │ Usage: let_sleep                                                                         │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  let_sleep                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  let_sleep() {                                                                        │
# │     ↳ Begin the let_sleep function definition; commands inside this block run when       │
# │ let_sleep is invoked.                                                                    │
# │ 02  echo "${_let_sleep_msgs[$((RANDOM % ${#_let_sleep_msg…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 03  sudo pmset -a disablesleep 0                                                         │
# │     ↳ Use macOS pmset with administrator privileges to restore normal system sleep       │
# │ behavior.                                                                                │
# │ 04  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

let_sleep() {
    echo "${_let_sleep_msgs[$((RANDOM % ${#_let_sleep_msgs[@]} + 1))]}"
    sudo pmset -a disablesleep 0
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  awake_status                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Check sleep policy — Reads pmset state and prints whether system sleep is currently      │
# │ disabled.                                                                                │
# │ Usage: awake_status                                                                      │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  awake_status                                                              │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  awake_status() {                                                                     │
# │     ↳ Begin the awake_status function definition; commands inside this block run when    │
# │ awake_status is invoked.                                                                 │
# │ 02  local sleep_state=$(pmset -g | grep -i "SleepDisabled…                               │
# │     ↳ Declare function-local variable(s) for this invocation: sleep_state=$(pmset -g |   │
# │ grep -i "SleepDisabled").                                                                │
# │ 03  if echo "$sleep_state" | grep -q "1"; then                                           │
# │     ↳ Test this condition before entering the guarded block: echo "$sleep_state" |       │
# │ grep -q "1".                                                                             │
# │ 04  echo "${_awake_status_awake_msgs[$((RANDOM % ${#_awak…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 06  echo "${_awake_status_asleep_msgs[$((RANDOM % ${#_awa…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 07  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 08  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

awake_status() {
    local sleep_state=$(pmset -g | grep -i "SleepDisabled")
    if echo "$sleep_state" | grep -q "1"; then
        echo "${_awake_status_awake_msgs[$((RANDOM % ${#_awake_status_awake_msgs[@]} + 1))]}  ($sleep_state)"
    else
        echo "${_awake_status_asleep_msgs[$((RANDOM % ${#_awake_status_asleep_msgs[@]} + 1))]}  ($sleep_state)"
    fi
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  comfy_venv                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Activate ComfyUI environment — Activates the ComfyUI Python virtual environment and      │
# │ prints a ready message.                                                                  │
# │ Usage: comfy_venv                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  comfy_venv                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  comfy_venv() {                                                                       │
# │     ↳ Begin the comfy_venv function definition; commands inside this block run when      │
# │ comfy_venv is invoked.                                                                   │
# │ 02  source ~/Workshop/craftlane/tools/ComfyUI/venv/bin/ac…                               │
# │     ↳ Load and execute ~/Workshop/craftlane/tools/ComfyUI/venv/bin/activate in the       │
# │ current shell so its functions/settings become available here.                           │
# │ 03  echo "🐍 ComfyUI venv activated. Ready to summon some …                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 04  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

comfy_venv() {
    source ~/Workshop/craftlane/tools/ComfyUI/venv/bin/activate
    echo "🐍 ComfyUI venv activated. Ready to summon some pixels."
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  comfy_start                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Launch ComfyUI — Activates the ComfyUI virtualenv, changes into the project directory    │
# │ and starts main.py.                                                                      │
# │ Usage: comfy_start                                                                       │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  comfy_start                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  comfy_start() {                                                                      │
# │     ↳ Begin the comfy_start function definition; commands inside this block run when     │
# │ comfy_start is invoked.                                                                  │
# │ 02  comfy_venv                                                                           │
# │     ↳ Call comfy_venv first so the correct ComfyUI Python virtual environment is         │
# │ active.                                                                                  │
# │ 03  cd ~/Workshop/craftlane/tools/ComfyUI                                                │
# │     ↳ Change into the ComfyUI project directory before starting its Python server.       │
# │ 04  echo "🚀 Launching ComfyUI..."                                                        │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  python main.py                                                                       │
# │     ↳ Launch ComfyUI by running its main Python entry point.                             │
# │ 06  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

comfy_start() {
    comfy_venv
    cd ~/Workshop/craftlane/tools/ComfyUI
    echo "🚀 Launching ComfyUI..."
    python main.py
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  show_dotfiles                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Show Finder dotfiles — Enables AppleShowAllFiles in Finder and restarts Finder so hidden │
# │ files become visible.                                                                    │
# │ Usage: show_dotfiles                                                                     │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  show_dotfiles                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  show_dotfiles() {                                                                    │
# │     ↳ Begin the show_dotfiles function definition; commands inside this block run when   │
# │ show_dotfiles is invoked.                                                                │
# │ 02  echo "Now you see me"                                                                │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 03  defaults write com.apple.finder AppleShowAllFiles YES                                │
# │     ↳ Set Finder’s AppleShowAllFiles preference to YES so hidden dotfiles become         │
# │ visible.                                                                                 │
# │ 04  killall Finder                                                                       │
# │     ↳ Restart Finder so the changed hidden-file preference takes effect immediately.     │
# │ 05  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

show_dotfiles() {
    echo "Now you see me"
    defaults write com.apple.finder AppleShowAllFiles YES
    killall Finder
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  hide_dotfiles                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Hide Finder dotfiles — Disables AppleShowAllFiles in Finder and restarts Finder so       │
# │ hidden files return to normal.                                                           │
# │ Usage: hide_dotfiles                                                                     │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  hide_dotfiles                                                             │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  hide_dotfiles() {                                                                    │
# │     ↳ Begin the hide_dotfiles function definition; commands inside this block run when   │
# │ hide_dotfiles is invoked.                                                                │
# │ 02  echo "Now you don't "                                                                │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 03  defaults write com.apple.finder AppleShowAllFiles NO                                 │
# │     ↳ Set Finder’s AppleShowAllFiles preference to NO so hidden dotfiles are hidden      │
# │ again.                                                                                   │
# │ 04  killall Finder                                                                       │
# │     ↳ Restart Finder so the changed hidden-file preference takes effect immediately.     │
# │ 05  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

hide_dotfiles() {
    echo "Now you don't "
    defaults write com.apple.finder AppleShowAllFiles NO
    killall Finder
}

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 07  /  FLIGHTDECK TOOLCHAIN                                                              ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ ESP32-S3 firmware compilation and OTA upload helpers for the FlightDeck panel.           ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  flightdeck-flash                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck OTA flash — legacy v1 — Finds a matching compiled binary and uploads it over  │
# │ OTA while deriving a progress bar from espota dots.                                      │
# │ Usage: flightdeck-flash                                                                  │
# │ Note: Definition 1 of 4. Later definitions override this implementation.                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  flightdeck-flash                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  flightdeck-flash() {                                                                 │
# │     ↳ Begin the flightdeck-flash function definition; commands inside this block run     │
# │ when flightdeck-flash is invoked.                                                        │
# │ 02  local BIN=$(find ~/Library/Caches/arduino/sketches -n…                               │
# │     ↳ Declare function-local variable(s) for this invocation: BIN=$(find                 │
# │ ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" 2>/dev/null | head      │
# │ -1).                                                                                     │
# │ 03  if [ -z "$BIN" ]; then                                                               │
# │     ↳ Test this condition before entering the guarded block: [ -z "$BIN" ].              │
# │ 04  echo "❌ No .bin found. Compile first."                                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 06  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 07  echo "🛫  FlightDeck OTA → 192.168.1.100"                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 08  local MSGS=("Bribing the avionics..." "Teaching ESP32…                               │
# │     ↳ Declare function-local variable(s) for this invocation: MSGS=("Bribing the         │
# │ avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging      │
# │ the flight deck..." "Almost there, don't touch anything...").                            │
# │ 09  python3 ~/Library/Arduino15/packages/esp32/hardware/e…                               │
# │     ↳ Invoke Espressif’s OTA uploader script with Python.                                │
# │ 10  -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" 2…                               │
# │     ↳ Supply the FlightDeck panel IP, OTA port, password, and firmware binary; merge     │
# │ uploader stderr into stdout for progress parsing.                                        │
# │ 11  local dots=0 idx=0                                                                   │
# │     ↳ Declare function-local variable(s) for this invocation: dots=0 idx=0.              │
# │ 12  while IFS= read -r -n1 c; do                                                         │
# │     ↳ Repeat the following block while this condition/reader remains active: IFS= read   │
# │ -r -n1 c.                                                                                │
# │ 13  [[ "$c" != "." ]] && continue                                                        │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# │ 14  dots=$((dots+1))                                                                     │
# │     ↳ Assign dots the value/expression $((dots+1)) for later use in this block.          │
# │ 15  local pct=$((dots*100/550)); [[ $pct -gt 99 ]] && pct…                               │
# │     ↳ Declare function-local variable(s) for this invocation: pct=$((dots*100/550));     │
# │ [[ $pct -gt 99 ]] && pct=99.                                                             │
# │ 16  local f=$((pct/5)) bar=""                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: f=$((pct/5)) bar="".       │
# │ 17  for ((i=0;i<f;i++)); do bar+="█"; done                                               │
# │     ↳ Iterate over ((i=0;i<f;i++)); do bar+="█"; done and run the following block for    │
# │ each item.                                                                               │
# │ 18  for ((i=f;i<20;i++)); do bar+="░"; done                                              │
# │     ↳ Iterate over ((i=f;i<20;i++)); do bar+="░"; done and run the following block for   │
# │ each item.                                                                               │
# │ 19  (( dots % 80 == 0 )) && idx=$(( (idx+1) % 5 ))                                       │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 20  printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 21  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 22  printf "\r  [████████████████████] 100%%  Done!      …                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 23  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 24  echo "✅  Rebooting... panel back at http://192.168.1.…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 25  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  fd-flash                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck flash alias — legacy binding 1 — Maps fd-flash to the current flightdeck-     │
# │ flash function.                                                                          │
# │ Usage: fd-flash                                                                          │
# │ Note: The function is redefined later, so the alias ultimately resolves to the final     │
# │ function body.                                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  fd-flash                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias fd-flash="flightdeck-flash"                                                    │
# │     ↳ Create the fd-flash shortcut so typing it expands to "flightdeck-flash".           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias fd-flash="flightdeck-flash"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  flightdeck-flash                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck OTA flash — legacy v2 — Uploads a matching binary over OTA and parses espota  │
# │ output line-by-line to drive the progress indicator.                                     │
# │ Usage: flightdeck-flash                                                                  │
# │ Note: Definition 2 of 4. Later definitions override this implementation.                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  flightdeck-flash                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  flightdeck-flash() {                                                                 │
# │     ↳ Begin the flightdeck-flash function definition; commands inside this block run     │
# │ when flightdeck-flash is invoked.                                                        │
# │ 02  local BIN=$(find ~/Library/Caches/arduino/sketches -n…                               │
# │     ↳ Declare function-local variable(s) for this invocation: BIN=$(find                 │
# │ ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" 2>/dev/null | head      │
# │ -1).                                                                                     │
# │ 03  if [ -z "$BIN" ]; then                                                               │
# │     ↳ Test this condition before entering the guarded block: [ -z "$BIN" ].              │
# │ 04  echo "❌ No .bin found. Compile first."                                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 06  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 07  echo "🛫  FlightDeck OTA → 192.168.1.100"                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 08  local MSGS=("Bribing the avionics..." "Teaching ESP32…                               │
# │     ↳ Declare function-local variable(s) for this invocation: MSGS=("Bribing the         │
# │ avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging      │
# │ the flight deck..." "Almost there, don't touch anything...").                            │
# │ 09  python3 ~/Library/Arduino15/packages/esp32/hardware/e…                               │
# │     ↳ Invoke Espressif’s OTA uploader script with Python.                                │
# │ 10  -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" 2…                               │
# │     ↳ Supply the FlightDeck panel IP, OTA port, password, and firmware binary; merge     │
# │ uploader stderr into stdout for progress parsing.                                        │
# │ 11  local dots=0 idx=0                                                                   │
# │     ↳ Declare function-local variable(s) for this invocation: dots=0 idx=0.              │
# │ 12  while IFS= read -r line; do                                                          │
# │     ↳ Repeat the following block while this condition/reader remains active: IFS= read   │
# │ -r line.                                                                                 │
# │ 13  for ((i=0; i<${#line}; i++)); do                                                     │
# │     ↳ Iterate over ((i=0; i<${#line}; i++)) and run the following block for each item.   │
# │ 14  [[ "${line:$i:1}" != "." ]] && continue                                              │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# │ 15  dots=$((dots+1))                                                                     │
# │     ↳ Assign dots the value/expression $((dots+1)) for later use in this block.          │
# │ 16  local pct=$((dots*100/550)); [[ $pct -gt 99 ]] && pct…                               │
# │     ↳ Declare function-local variable(s) for this invocation: pct=$((dots*100/550));     │
# │ [[ $pct -gt 99 ]] && pct=99.                                                             │
# │ 17  local f=$((pct/5)) bar=""                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: f=$((pct/5)) bar="".       │
# │ 18  for ((j=0;j<f;j++)); do bar+="█"; done                                               │
# │     ↳ Iterate over ((j=0;j<f;j++)); do bar+="█"; done and run the following block for    │
# │ each item.                                                                               │
# │ 19  for ((j=f;j<20;j++)); do bar+="░"; done                                              │
# │     ↳ Iterate over ((j=f;j<20;j++)); do bar+="░"; done and run the following block for   │
# │ each item.                                                                               │
# │ 20  (( dots % 80 == 0 )) && idx=$(( (idx+1) % 5 ))                                       │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 21  printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 22  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 23  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 24  printf "\r  [████████████████████] 100%%  Done!      …                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 25  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 26  echo "✅  Rebooting... panel back at http://192.168.1.…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 27  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  fd-flash                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck flash alias — legacy binding 2 — Maps fd-flash to the current flightdeck-     │
# │ flash function.                                                                          │
# │ Usage: fd-flash                                                                          │
# │ Note: The function is redefined later, so the alias ultimately resolves to the final     │
# │ function body.                                                                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  fd-flash                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias fd-flash="flightdeck-flash"                                                    │
# │     ↳ Create the fd-flash shortcut so typing it expands to "flightdeck-flash".           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias fd-flash="flightdeck-flash"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  flightdeck-compile                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Compile FlightDeck firmware — Runs arduino-cli for ESP32-S3, displays approximate build  │
# │ progress and surfaces compiler warnings/errors plus memory usage lines.                  │
# │ Usage: flightdeck-compile                                                                │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  flightdeck-compile                                                              │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Arduino source                                                                           │
# │      │                                                                                   │
# │      ▼                                                                                   │
# │ arduino-cli compile (ESP32-S3)                                                           │
# │      │                                                                                   │
# │      ├─ parse compile output → progress bar / warnings / errors                          │
# │      │                                                                                   │
# │      └─ exit status 0? → success : failure                                               │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  flightdeck-compile                                                        │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  flightdeck-compile() {                                                               │
# │     ↳ Begin the flightdeck-compile function definition; commands inside this block run   │
# │ when flightdeck-compile is invoked.                                                      │
# │ 02  echo "🔧  Compiling FlightDeck..."                                                    │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 03  local MSGS=("Crunching C++..." "Compiling LovyanGFX..…                               │
# │     ↳ Declare function-local variable(s) for this invocation: MSGS=("Crunching C++..."   │
# │ "Compiling LovyanGFX..." "Building HTML panel..." "Linking firmware..." "Almost          │
# │ done...").                                                                               │
# │ 04  local step=0                                                                         │
# │     ↳ Declare function-local variable(s) for this invocation: step=0.                    │
# │ 05  arduino-cli compile \                                                                │
# │     ↳ Start an Arduino CLI compile command.                                              │
# │ 06  --fqbn esp32:esp32:esp32s3 \                                                         │
# │     ↳ Target the ESP32-S3 board definition.                                              │
# │ 07  --build-property 'build.usbmode=OTG' \                                               │
# │     ↳ Set the USB mode build property to OTG.                                            │
# │ 08  --verbose \                                                                          │
# │     ↳ Enable verbose compiler output so progress/errors can be parsed.                   │
# │ 09  ~/Downloads/msfs_panel_v28 2>&1 | {                                                  │
# │     ↳ Compile the FlightDeck sketch located in ~/Downloads/msfs_panel_v28 and merge      │
# │ stderr into stdout for the following pipe.                                               │
# │ 10  local files=0 total=60 bar=""                                                        │
# │     ↳ Declare function-local variable(s) for this invocation: files=0 total=60 bar="".   │
# │ 11  while IFS= read -r line; do                                                          │
# │     ↳ Repeat the following block while this condition/reader remains active: IFS= read   │
# │ -r line.                                                                                 │
# │ 12  if [[ "$line" == *"Compiling"* ]] || [[ "$line" == *"…                               │
# │     ↳ Test this condition before entering the guarded block: [[ "$line" ==               │
# │ *"Compiling"* ]] || [[ "$line" == *"ar rcs"* ]].                                         │
# │ 13  files=$((files+1))                                                                   │
# │     ↳ Assign files the value/expression $((files+1)) for later use in this block.        │
# │ 14  local pct=$((files*100/total)); [[ $pct -gt 99 ]] && …                               │
# │     ↳ Declare function-local variable(s) for this invocation:                            │
# │ pct=$((files*100/total)); [[ $pct -gt 99 ]] && pct=99.                                   │
# │ 15  local f=$((pct/5)) bar=""                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: f=$((pct/5)) bar="".       │
# │ 16  for ((i=0;i<f;i++)); do bar+="█"; done                                               │
# │     ↳ Iterate over ((i=0;i<f;i++)); do bar+="█"; done and run the following block for    │
# │ each item.                                                                               │
# │ 17  for ((i=f;i<20;i++)); do bar+="░"; done                                              │
# │     ↳ Iterate over ((i=f;i<20;i++)); do bar+="░"; done and run the following block for   │
# │ each item.                                                                               │
# │ 18  local idx=$((files % 5))                                                             │
# │     ↳ Declare function-local variable(s) for this invocation: idx=$((files % 5)).        │
# │ 19  printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 20  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 21  if [[ "$line" == *"error:"* ]]; then                                                 │
# │     ↳ Test this condition before entering the guarded block: [[ "$line" == *"error:"*    │
# │ ]].                                                                                      │
# │ 22  printf "\n❌  %s\n" "$line"                                                           │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 23  elif [[ "$line" == *"warning:"* ]]; then                                             │
# │     ↳ Test an additional condition when the previous if/elif condition did not match.    │
# │ 24  printf "\n⚠️   %s\n" "$line"                                                         │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 25  elif [[ "$line" == "Sketch uses"* ]]; then                                           │
# │     ↳ Test an additional condition when the previous if/elif condition did not match.    │
# │ 26  printf "\r  [████████████████████] 100%%  Done!      …                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 27  echo "📦  $line"                                                                      │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 28  elif [[ "$line" == "Global variables"* ]]; then                                      │
# │     ↳ Test an additional condition when the previous if/elif condition did not match.    │
# │ 29  echo "💾  $line"                                                                      │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 30  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 31  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 32  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 33  local EXIT=${PIPESTATUS[0]}                                                          │
# │     ↳ Declare function-local variable(s) for this invocation: EXIT=${PIPESTATUS[0]}.     │
# │ 34  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 35  if (( EXIT == 0 )); then                                                             │
# │     ↳ Test this condition before entering the guarded block: (( EXIT == 0 )).            │
# │ 36  echo "✅  Compile successful!"                                                        │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 37  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 38  echo "❌  Compile failed — check errors above"                                        │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 39  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 40  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  flightdeck-flash                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck OTA flash — legacy v3 — Runs espota in the background with a spinner,         │
# │ captures uploader output to /tmp/ota_out.txt and reports success/failure.                │
# │ Usage: flightdeck-flash                                                                  │
# │ Note: Definition 3 of 4. The final definition below overrides it.                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  flightdeck-flash                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  flightdeck-flash() {                                                                 │
# │     ↳ Begin the flightdeck-flash function definition; commands inside this block run     │
# │ when flightdeck-flash is invoked.                                                        │
# │ 02  local BIN=$(find ~/Library/Caches/arduino/sketches -n…                               │
# │     ↳ Declare function-local variable(s) for this invocation: BIN=$(find                 │
# │ ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" 2>/dev/null | head      │
# │ -1).                                                                                     │
# │ 03  if [ -z "$BIN" ]; then                                                               │
# │     ↳ Test this condition before entering the guarded block: [ -z "$BIN" ].              │
# │ 04  echo "❌ No .bin found. Compile first."                                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 06  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 07  local SIZE=$(du -h "$BIN" | cut -f1)                                                 │
# │     ↳ Declare function-local variable(s) for this invocation: SIZE=$(du -h "$BIN" |      │
# │ cut -f1).                                                                                │
# │ 08  echo "🛫  FlightDeck OTA → 192.168.1.100 ($SIZE)"                                     │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 09  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 10  local MSGS=("Bribing the avionics..." "Teaching ESP32…                               │
# │     ↳ Declare function-local variable(s) for this invocation: MSGS=("Bribing the         │
# │ avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging      │
# │ the flight deck..." "Almost there...").                                                  │
# │ 11  local i=0                                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: i=0.                       │
# │ 12  local SPIN=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')                                 │
# │     ↳ Declare function-local variable(s) for this invocation: SPIN=('⠋' '⠙' '⠹' '⠸'      │
# │ '⠼' '⠴' '⠦' '⠧' '⠇' '⠏').                                                                │
# │ 13  python3 ~/Library/Arduino15/packages/esp32/hardware/e…                               │
# │     ↳ Invoke Espressif’s OTA uploader script with Python.                                │
# │ 14  -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" >…                               │
# │     ↳ Supply the FlightDeck panel IP, OTA port, password, and firmware binary; merge     │
# │ uploader stderr into stdout for progress parsing.                                        │
# │ 15  local PID=$!                                                                         │
# │     ↳ Declare function-local variable(s) for this invocation: PID=$!.                    │
# │ 16  local frame=0                                                                        │
# │     ↳ Declare function-local variable(s) for this invocation: frame=0.                   │
# │ 17  while kill -0 $PID 2>/dev/null; do                                                   │
# │     ↳ Repeat the following block while this condition/reader remains active: kill -0     │
# │ $PID 2>/dev/null.                                                                        │
# │ 18  local spin="${SPIN[$((frame % 10))]}"                                                │
# │     ↳ Declare function-local variable(s) for this invocation: spin="${SPIN[$((frame %    │
# │ 10))]}".                                                                                 │
# │ 19  local msg="${MSGS[$((frame / 10 % 5))]}"                                             │
# │     ↳ Declare function-local variable(s) for this invocation: msg="${MSGS[$((frame /     │
# │ 10 % 5))]}".                                                                             │
# │ 20  printf "\r  %s  %s  " "$spin" "$msg"                                                 │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 21  frame=$((frame + 1))                                                                 │
# │     ↳ Assign frame the value/expression $((frame + 1)) for later use in this block.      │
# │ 22  sleep 0.1                                                                            │
# │     ↳ Pause briefly before the next status check/update.                                 │
# │ 23  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 24  wait $PID                                                                            │
# │     ↳ Wait for the background process to finish and collect its exit status.             │
# │ 25  local EXIT=$?                                                                        │
# │     ↳ Declare function-local variable(s) for this invocation: EXIT=$?.                   │
# │ 26  printf "\r  ✅  Upload complete!                    \n"                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 27  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 28  if [ $EXIT -eq 0 ]; then                                                             │
# │     ↳ Test this condition before entering the guarded block: [ $EXIT -eq 0 ].            │
# │ 29  echo "✅  Rebooting... panel back at http://192.168.1.…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 30  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 31  echo "❌  Upload failed:"                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 32  cat /tmp/ota_out.txt                                                                 │
# │     ↳ Print the captured OTA uploader output so a failed upload can be diagnosed.        │
# │ 33  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 34  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  fd-compile                                                                     │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck compile alias — Short command for flightdeck-compile.                         │
# │ Usage: fd-compile                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  fd-compile                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias fd-compile="flightdeck-compile"                                                │
# │     ↳ Create the fd-compile shortcut so typing it expands to "flightdeck-compile".       │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias fd-compile="flightdeck-compile"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  fd-upload                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck compile + upload — Runs fd-compile and, only if compilation succeeds, runs    │
# │ fd-flash.                                                                                │
# │ Usage: fd-upload                                                                         │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  fd-upload                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias fd-upload="fd-compile && fd-flash"                                             │
# │     ↳ Create the fd-upload shortcut so typing it expands to "fd-compile && fd-flash".    │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias fd-upload="fd-compile && fd-flash"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  flightdeck-flash                                                            │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck OTA flash — effective — Selects the newest compiled binary, reports its age,  │
# │ warns if older than five minutes, then uploads it to 192.168.1.100.                      │
# │ Usage: flightdeck-flash                                                                  │
# │ Note: Definition 4 of 4. This is the implementation Zsh keeps.                           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  flightdeck-flash                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Locate newest compiled .bin                                                              │
# │         │                                                                                │
# │         ├─ none → ask to compile first → return                                          │
# │         │                                                                                │
# │         ▼                                                                                │
# │ Check binary age (>5 min → warning)                                                      │
# │         │                                                                                │
# │         ▼                                                                                │
# │ espota.py → 192.168.1.100:3232                                                           │
# │         │                                                                                │
# │         ▼                                                                                │
# │ render OTA progress → panel reboots                                                      │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  flightdeck-flash                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  flightdeck-flash() {                                                                 │
# │     ↳ Begin the flightdeck-flash function definition; commands inside this block run     │
# │ when flightdeck-flash is invoked.                                                        │
# │ 02  local BIN=$(find ~/Library/Caches/arduino/sketches -n…                               │
# │     ↳ Declare function-local variable(s) for this invocation: BIN=$(find                 │
# │ ~/Library/Caches/arduino/sketches -name "msfs_panel_v28.ino.bin" -print0 | xargs -0 ls   │
# │ -t 2>/dev/null | head -1).                                                               │
# │ 03  if [ -z "$BIN" ]; then                                                               │
# │     ↳ Test this condition before entering the guarded block: [ -z "$BIN" ].              │
# │ 04  echo "❌ No .bin found. Compile first."                                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  return 1                                                                             │
# │     ↳ Exit the current function immediately with status 1.                               │
# │ 06  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 07  local AGE=$(( $(date +%s) - $(stat -f %m "$BIN") ))                                  │
# │     ↳ Declare function-local variable(s) for this invocation: AGE=$(( $(date +%s) -      │
# │ $(stat -f %m "$BIN") )).                                                                 │
# │ 08  echo "🛫  FlightDeck OTA → 192.168.1.100"                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 09  echo "📦  Binary: $BIN"                                                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 10  echo "🕐  Compiled ${AGE}s ago"                                                       │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 11  if [ $AGE -gt 300 ]; then                                                            │
# │     ↳ Test this condition before entering the guarded block: [ $AGE -gt 300 ].           │
# │ 12  echo "⚠️   Warning: bin is over 5 minutes old — did c…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 13  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 14  local MSGS=("Bribing the avionics..." "Teaching ESP32…                               │
# │     ↳ Declare function-local variable(s) for this invocation: MSGS=("Bribing the         │
# │ avionics..." "Teaching ESP32 new tricks..." "Overclocking the vibes..." "Defragging      │
# │ the flight deck..." "Almost there, don't touch anything...").                            │
# │ 15  python3 ~/Library/Arduino15/packages/esp32/hardware/e…                               │
# │     ↳ Invoke Espressif’s OTA uploader script with Python.                                │
# │ 16  -i 192.168.1.100 -p 3232 -a flightdeck123 -f "$BIN" 2…                               │
# │     ↳ Supply the FlightDeck panel IP, OTA port, password, and firmware binary; merge     │
# │ uploader stderr into stdout for progress parsing.                                        │
# │ 17  local dots=0 idx=0                                                                   │
# │     ↳ Declare function-local variable(s) for this invocation: dots=0 idx=0.              │
# │ 18  while IFS= read -r line; do                                                          │
# │     ↳ Repeat the following block while this condition/reader remains active: IFS= read   │
# │ -r line.                                                                                 │
# │ 19  for ((i=0; i<${#line}; i++)); do                                                     │
# │     ↳ Iterate over ((i=0; i<${#line}; i++)) and run the following block for each item.   │
# │ 20  [[ "${line:$i:1}" != "." ]] && continue                                              │
# │     ↳ Evaluate this shell test expression; its success/failure controls the              │
# │ surrounding conditional logic.                                                           │
# │ 21  dots=$((dots+1))                                                                     │
# │     ↳ Assign dots the value/expression $((dots+1)) for later use in this block.          │
# │ 22  local pct=$((dots*100/550)); [[ $pct -gt 99 ]] && pct…                               │
# │     ↳ Declare function-local variable(s) for this invocation: pct=$((dots*100/550));     │
# │ [[ $pct -gt 99 ]] && pct=99.                                                             │
# │ 23  local f=$((pct/5)) bar=""                                                            │
# │     ↳ Declare function-local variable(s) for this invocation: f=$((pct/5)) bar="".       │
# │ 24  for ((j=0;j<f;j++)); do bar+="█"; done                                               │
# │     ↳ Iterate over ((j=0;j<f;j++)); do bar+="█"; done and run the following block for    │
# │ each item.                                                                               │
# │ 25  for ((j=f;j<20;j++)); do bar+="░"; done                                              │
# │     ↳ Iterate over ((j=f;j<20;j++)); do bar+="░"; done and run the following block for   │
# │ each item.                                                                               │
# │ 26  (( dots % 80 == 0 )) && idx=$(( (idx+1) % 5 ))                                       │
# │     ↳ Evaluate this Zsh arithmetic expression, typically updating a counter or           │
# │ checking a numeric condition.                                                            │
# │ 27  printf "\r  [%s] %3d%%  %s  " "$bar" "$pct" "${MSGS[$…                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 28  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 29  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 30  printf "\r  [████████████████████] 100%%  Done!      …                               │
# │     ↳ Print formatted terminal output without relying on echo’s                          │
# │ implementation-specific formatting behavior.                                             │
# │ 31  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# │ 32  echo "✅  Rebooting... panel back at http://192.168.1.…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 33  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ ALIAS  /  fd-flash                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ FlightDeck flash alias — effective — Short command for the final effective flightdeck-   │
# │ flash function.                                                                          │
# │ Usage: fd-flash                                                                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  fd-flash                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  alias fd-flash="flightdeck-flash"                                                    │
# │     ↳ Create the fd-flash shortcut so typing it expands to "flightdeck-flash".           │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

alias fd-flash="flightdeck-flash"

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ 08  /  LOCAL AI RUNTIME                                                                  ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ Persistent llama.cpp controls for the Works On My Mac Qwen coding model and OCI CLI      ║
# ║ authentication mode.                                                                     ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  MODEL CONFIGURATION                                                           │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Set the GGUF model path, API port, PID file and log file used by the persistent Qwen     │
# │ llama.cpp service.                                                                       │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  MODEL CONFIGURATION                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  export QWEN_MODEL="/Users/ebi/Workshop/craftlane/tool…                               │
# │     ↳ Export                                                                             │
# │ QWEN_MODEL="/Users/ebi/Workshop/craftlane/tools/LLMs/llm-models/Qwen3.5-9B-UD-Q4_K_XL.gg │
# │ so this value is available to this shell and child processes.                            │
# │ 02  export QWEN_PORT="9931"                                                              │
# │     ↳ Export QWEN_PORT="9931" so this value is available to this shell and child         │
# │ processes.                                                                               │
# │ 03  export QWEN_PID="/tmp/qwen-llama.pid"                                                │
# │     ↳ Export QWEN_PID="/tmp/qwen-llama.pid" so this value is available to this shell     │
# │ and child processes.                                                                     │
# │ 04  export QWEN_LOG="/tmp/qwen-llama.log"                                                │
# │     ↳ Export QWEN_LOG="/tmp/qwen-llama.log" so this value is available to this shell     │
# │ and child processes.                                                                     │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

export QWEN_MODEL="/Users/ebi/Workshop/craftlane/tools/LLMs/llm-models/Qwen3.5-9B-UD-Q4_K_XL.gguf"
export QWEN_PORT="9931"
export QWEN_PID="/tmp/qwen-llama.pid"
export QWEN_LOG="/tmp/qwen-llama.log"

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  qwen-start                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Start Works On My Mac — Starts Qwen 3.5 9B with llama-server in the background at 256K   │
# │ context, records its PID/log and verifies startup.                                       │
# │ Usage: qwen-start                                                                        │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  qwen-start                                                                      │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ qwen-start                                                                               │
# │     │                                                                                    │
# │     ├─ PID file points to live process? → already running → return                       │
# │     │                                                                                    │
# │     ▼                                                                                    │
# │ nohup llama-server (Qwen 3.5 9B, 256K context, port 9931)                                │
# │     │                                                                                    │
# │     ├─ save PID → wait briefly                                                           │
# │     │                                                                                    │
# │     └─ process alive? → print API details : show last log lines + clean PID              │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  qwen-start                                                                │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  qwen-start() {                                                                       │
# │     ↳ Begin the qwen-start function definition; commands inside this block run when      │
# │ qwen-start is invoked.                                                                   │
# │ 02  if [ -f "$QWEN_PID" ] && kill -0 "$(cat "$QWEN_PID")"…                               │
# │     ↳ Test this condition before entering the guarded block: [ -f "$QWEN_PID" ] &&       │
# │ kill -0 "$(cat "$QWEN_PID")" 2>/dev/null.                                                │
# │ 03  echo "Works On My Mac is already running on port $QWE…                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 04  return                                                                               │
# │     ↳ Return from the current function immediately using the current/previous command    │
# │ status.                                                                                  │
# │ 05  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 06  echo "Starting Works On My Mac..."                                                   │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 07  echo "Model: Qwen 3.5 9B"                                                            │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 08  echo "Context: 256K"                                                                 │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 09  nohup llama-server \                                                                 │
# │     ↳ Start llama-server under nohup so it survives terminal detachment.                 │
# │ 10  -m "$QWEN_MODEL" \                                                                   │
# │     ↳ Load the GGUF model from $QWEN_MODEL.                                              │
# │ 11  -ngl 99 \                                                                            │
# │     ↳ Offload 99 model layers to the GPU.                                                │
# │ 12  -c 262144 \                                                                          │
# │     ↳ Allocate a 262,144-token (256K) context window.                                    │
# │ 13  --parallel 1 \                                                                       │
# │     ↳ Use one inference slot/parallel request.                                           │
# │ 14  --flash-attn on \                                                                    │
# │     ↳ Enable Flash Attention.                                                            │
# │ 15  --cache-type-k q8_0 \                                                                │
# │     ↳ Store the key KV cache in q8_0 format to reduce memory use.                        │
# │ 16  --cache-type-v q8_0 \                                                                │
# │     ↳ Store the value KV cache in q8_0 format to reduce memory use.                      │
# │ 17  --port "$QWEN_PORT" \                                                                │
# │     ↳ Listen on the configured $QWEN_PORT.                                               │
# │ 18  --alias works-on-my-mac \                                                            │
# │     ↳ Expose the model to API clients under the alias works-on-my-mac.                   │
# │ 19  > "$QWEN_LOG" 2>&1 &                                                                 │
# │     ↳ Redirect stdout and stderr to $QWEN_LOG and launch the server in the background.   │
# │ 20  echo $! > "$QWEN_PID"                                                                │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 21  sleep 3                                                                              │
# │     ↳ Pause briefly before the next status check/update.                                 │
# │ 22  if kill -0 "$(cat "$QWEN_PID")" 2>/dev/null; then                                    │
# │     ↳ Test this condition before entering the guarded block: kill -0 "$(cat              │
# │ "$QWEN_PID")" 2>/dev/null.                                                               │
# │ 23  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 24  echo "Works On My Mac started."                                                      │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 25  echo "PID: $(cat "$QWEN_PID")"                                                       │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 26  echo "API: http://127.0.0.1:$QWEN_PORT/v1"                                           │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 27  echo "Context: 256K"                                                                 │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 28  echo "Log: $QWEN_LOG"                                                                │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 29  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 30  echo ""                                                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 31  echo "Works On My Mac failed to start."                                              │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 32  echo "Last log entries:"                                                             │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 33  tail -40 "$QWEN_LOG"                                                                 │
# │     ↳ Show the last 40 lines of the server log to explain why startup failed.            │
# │ 34  rm -f "$QWEN_PID"                                                                    │
# │     ↳ Remove this file without prompting and without erroring when it is already         │
# │ absent.                                                                                  │
# │ 35  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 36  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  qwen-stop                                                                   │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Stop Works On My Mac — Reads the stored PID, sends a normal termination signal, waits    │
# │ for exit and removes the PID file.                                                       │
# │ Usage: qwen-stop                                                                         │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  qwen-stop                                                                       │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ qwen-stop                                                                                │
# │     │                                                                                    │
# │     ├─ PID file missing → report stopped → return                                        │
# │     │                                                                                    │
# │     ├─ process alive → kill → wait until it exits                                        │
# │     └─ remove PID file                                                                   │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  qwen-stop                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  qwen-stop() {                                                                        │
# │     ↳ Begin the qwen-stop function definition; commands inside this block run when       │
# │ qwen-stop is invoked.                                                                    │
# │ 02  if [ ! -f "$QWEN_PID" ]; then                                                        │
# │     ↳ Test this condition before entering the guarded block: [ ! -f "$QWEN_PID" ].       │
# │ 03  echo "Works On My Mac is not running."                                               │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 04  return                                                                               │
# │     ↳ Return from the current function immediately using the current/previous command    │
# │ status.                                                                                  │
# │ 05  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 06  PID="$(cat "$QWEN_PID")"                                                             │
# │     ↳ Assign PID the value/expression "$(cat "$QWEN_PID")" for later use in this         │
# │ block.                                                                                   │
# │ 07  if kill -0 "$PID" 2>/dev/null; then                                                  │
# │     ↳ Test this condition before entering the guarded block: kill -0 "$PID"              │
# │ 2>/dev/null.                                                                             │
# │ 08  echo "Stopping Works On My Mac..."                                                   │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 09  kill "$PID"                                                                          │
# │     ↳ Send the normal termination signal to the recorded process ID.                     │
# │ 10  while kill -0 "$PID" 2>/dev/null; do                                                 │
# │     ↳ Repeat the following block while this condition/reader remains active: kill -0     │
# │ "$PID" 2>/dev/null.                                                                      │
# │ 11  sleep 1                                                                              │
# │     ↳ Pause briefly before the next status check/update.                                 │
# │ 12  done                                                                                 │
# │     ↳ End the current loop.                                                              │
# │ 13  echo "Works On My Mac stopped."                                                      │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 14  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 15  echo "Works On My Mac process is already stopped."                                   │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 16  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 17  rm -f "$QWEN_PID"                                                                    │
# │     ↳ Remove this file without prompting and without erroring when it is already         │
# │ absent.                                                                                  │
# │ 18  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  qwen-status                                                                 │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Check Works On My Mac — Reports whether the tracked Qwen llama-server process is running │
# │ and prints its API/PID/context details.                                                  │
# │ Usage: qwen-status                                                                       │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FLOW  /  qwen-status                                                                     │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ PID file exists + PID alive?                                                             │
# │        ├─ yes → print model / PID / context / API                                        │
# │        └─ no  → print stopped                                                            │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  qwen-status                                                               │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  qwen-status() {                                                                      │
# │     ↳ Begin the qwen-status function definition; commands inside this block run when     │
# │ qwen-status is invoked.                                                                  │
# │ 02  if [ -f "$QWEN_PID" ] && kill -0 "$(cat "$QWEN_PID")"…                               │
# │     ↳ Test this condition before entering the guarded block: [ -f "$QWEN_PID" ] &&       │
# │ kill -0 "$(cat "$QWEN_PID")" 2>/dev/null.                                                │
# │ 03  echo "Works On My Mac is running."                                                   │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 04  echo "Model: Qwen 3.5 9B"                                                            │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 05  echo "PID: $(cat "$QWEN_PID")"                                                       │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 06  echo "Context: 256K"                                                                 │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 07  echo "API: http://127.0.0.1:$QWEN_PORT/v1"                                           │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 08  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 09  echo "Works On My Mac is stopped."                                                   │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 10  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 11  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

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

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ FUNCTION  /  qwen-log                                                                    │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Follow Works On My Mac log — Streams the llama-server log with `tail -f`, or reports     │
# │ that no log exists yet.                                                                  │
# │ Usage: qwen-log                                                                          │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  qwen-log                                                                  │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  qwen-log() {                                                                         │
# │     ↳ Begin the qwen-log function definition; commands inside this block run when        │
# │ qwen-log is invoked.                                                                     │
# │ 02  if [ -f "$QWEN_LOG" ]; then                                                          │
# │     ↳ Test this condition before entering the guarded block: [ -f "$QWEN_LOG" ].         │
# │ 03  tail -f "$QWEN_LOG"                                                                  │
# │     ↳ Follow the log continuously, printing new lines as the running server writes       │
# │ them.                                                                                    │
# │ 04  else                                                                                 │
# │     ↳ Run this branch when the preceding if/elif condition was false.                    │
# │ 05  echo "No Works On My Mac log found."                                                 │
# │     ↳ Print this status/message text to the terminal.                                    │
# │ 06  fi                                                                                   │
# │     ↳ End the current if/elif/else conditional block.                                    │
# │ 07  }                                                                                    │
# │     ↳ End the current function or grouped command block.                                 │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

qwen-log() {
    if [ -f "$QWEN_LOG" ]; then
        tail -f "$QWEN_LOG"
    else
        echo "No Works On My Mac log found."
    fi
}

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ CONFIG  /  ORACLE CLOUD CLI                                                              │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Use OCI CLI security-token authentication for commands launched from this shell.         │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

# ┌──────────────────────────────────────────────────────────────────────────────────────────┐
# │ LINE GUIDE  /  ORACLE CLOUD CLI                                                          │
# ├──────────────────────────────────────────────────────────────────────────────────────────┤
# │ Read this map first; the Zsh block immediately below is intentionally left               │
# │ uninterrupted.                                                                           │
# │ Entries follow the executable lines in the same order as the code.                       │
# │                                                                                          │
# │ 01  export OCI_CLI_AUTH=security_token                                                   │
# │     ↳ Configure Oracle Cloud CLI to authenticate using a security token by default.      │
# └──────────────────────────────────────────────────────────────────────────────────────────┘

export OCI_CLI_AUTH=security_token

# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║ PEAKLOAD · DEVELOPMENT RESOURCE DASHBOARD                                    ║
# ╠══════════════════════════════════════════════════════════════════════════════╣
# ║ Color-coded view of memory pressure and the major development workloads.     ║
# ║                                                                              ║
# ║ peakload         One-time snapshot                                           ║
# ║ peakload watch   Refresh every 2 seconds                                     ║
# ║ pl               Shortcut                                                    ║
# ║ plw              Live shortcut                                               ║
# ╚══════════════════════════════════════════════════════════════════════════════╝


# ── ANSI colors ────────────────────────────────────────────────────────────────

_PL_GREEN=$'\033[1;32m'
_PL_YELLOW=$'\033[1;33m'
_PL_RED=$'\033[1;31m'
_PL_CYAN=$'\033[1;36m'
_PL_BLUE=$'\033[1;34m'
_PL_DIM=$'\033[2m'
_PL_BOLD=$'\033[1m'
_PL_RESET=$'\033[0m'


# ── Sum RSS for processes matching a pattern ──────────────────────────────────

_peakload_rss() {
    local pattern="$1"

    ps -axo rss=,comm= 2>/dev/null |
    awk -v pat="$pattern" '
        $0 ~ pat {
            total += $1
        }

        END {
            if (total == 0) {
                printf "—"
            } else if (total >= 1048576) {
                printf "%.1f GB", total / 1048576
            } else {
                printf "%.0f MB", total / 1024
            }
        }
    '
}


# ── Pick a color based on approximate process RAM usage ───────────────────────
#
# < 2 GB   → green
# 2–4 GB   → yellow
# > 4 GB   → red

_peakload_mem_color() {
    local value="$1"
    local mb

    if [[ "$value" == "—" ]]; then
        print -r -- "$_PL_DIM"
        return
    fi

    if [[ "$value" == *GB* ]]; then
        mb=$(awk -v v="$value" 'BEGIN {
            gsub(/ GB/, "", v)
            printf "%.0f", v * 1024
        }')
    else
        mb=$(awk -v v="$value" 'BEGIN {
            gsub(/ MB/, "", v)
            printf "%.0f", v
        }')
    fi

    if (( mb >= 4096 )); then
        print -r -- "$_PL_RED"

    elif (( mb >= 2048 )); then
        print -r -- "$_PL_YELLOW"

    else
        print -r -- "$_PL_GREEN"
    fi
}


# ── Print one aligned dashboard row ────────────────────────────────────────────

_peakload_row() {
    local label="$1"
    local value="$2"
    local color="$3"

    printf "│ %-13s ${color}%-54s${_PL_RESET} │\n" "$label" "$value"
}


# ── Generate one dashboard snapshot ───────────────────────────────────────────

_peakload_once() {

    local headroom
    local state
    local headroom_color

    local physmem

    local swap_used
    local swap_total
    local swap_pct
    local swap_display
    local swap_color

    local llm_pid
    local llm_cmd
    local llm_ctx
    local llm_ctx_display
    local llm_display
    local llm_color

    local android
    local ios
    local chrome
    local zed
    local vscode
    local vm


    # ── macOS memory headroom ────────────────────────────────────────────────

    headroom=$(
        memory_pressure 2>/dev/null |
        awk -F': ' '
            /System-wide memory free percentage/ {
                gsub(/%/, "", $2)
                print $2
                exit
            }
        '
    )

    [[ -z "$headroom" ]] && headroom="?"


    # ── Conditional overall condition ────────────────────────────────────────
    #
    # ASCII-only status markers are used here so Terminal width calculation
    # stays perfectly aligned.

    if [[ "$headroom" != "?" ]] && (( headroom >= 50 )); then

        state="[OK] COMFORTABLE"
        headroom_color="$_PL_GREEN"

    elif [[ "$headroom" != "?" ]] && (( headroom >= 25 )); then

        state="[WARN] BUSY"
        headroom_color="$_PL_YELLOW"

    else

        state="[HIGH] TIGHT"
        headroom_color="$_PL_RED"

    fi


    # ── Physical memory summary ──────────────────────────────────────────────

    physmem=$(
        top -l 1 -s 0 2>/dev/null |
        awk '
            /PhysMem:/ {
                sub(/^PhysMem: /, "")
                print
                exit
            }
        '
    )


    # ── Swap usage ───────────────────────────────────────────────────────────

    swap_used=$(
        sysctl -n vm.swapusage 2>/dev/null |
        awk '
            {
                for (i = 1; i <= NF; i++) {
                    if ($i == "used") {
                        value = $(i + 2)
                        gsub(/M/, "", value)
                        print value
                        exit
                    }
                }
            }
        '
    )

    swap_total=$(
        sysctl -n vm.swapusage 2>/dev/null |
        awk '
            {
                for (i = 1; i <= NF; i++) {
                    if ($i == "total") {
                        value = $(i + 2)
                        gsub(/M/, "", value)
                        print value
                        exit
                    }
                }
            }
        '
    )

    swap_display=$(
        awk -v used="$swap_used" -v total="$swap_total" '
            BEGIN {
                if (used == "" || total == "") {
                    printf "unknown"
                } else {
                    printf "%.1f / %.1f GB", used / 1024, total / 1024
                }
            }
        '
    )

    swap_pct=$(
        awk -v used="$swap_used" -v total="$swap_total" '
            BEGIN {
                if (total > 0)
                    printf "%.0f", (used / total) * 100
                else
                    print 0
            }
        '
    )


    # ── Swap color thresholds ────────────────────────────────────────────────
    #
    # Swap is historical, so thresholds are intentionally lenient.

    if (( swap_pct >= 85 )); then
        swap_color="$_PL_RED"

    elif (( swap_pct >= 50 )); then
        swap_color="$_PL_YELLOW"

    else
        swap_color="$_PL_GREEN"
    fi


    # ── Detect running llama-server and configured context size ──────────────

    llm_pid=$(pgrep -f 'llama-server' | head -1)

    if [[ -n "$llm_pid" ]]; then

        llm_cmd=$(ps -p "$llm_pid" -o command= 2>/dev/null)

        llm_ctx=$(
            print -r -- "$llm_cmd" |
            awk '
                {
                    for (i = 1; i <= NF; i++) {
                        if ($i == "-c" || $i == "--ctx-size") {
                            print $(i + 1)
                            exit
                        }
                    }
                }
            '
        )

        if [[ -n "$llm_ctx" ]]; then

            llm_ctx_display=$(
                awk -v tokens="$llm_ctx" '
                    BEGIN {
                        if (tokens >= 1024)
                            printf "%.0fK", tokens / 1024
                        else
                            printf "%d", tokens
                    }
                '
            )

        else
            llm_ctx_display="?"
        fi

        llm_display="$(_peakload_rss 'llama-server') · RUNNING · ${llm_ctx_display} ctx"
        llm_color="$_PL_CYAN"

    else

        llm_display="OFF"
        llm_color="$_PL_DIM"

    fi


    # ── Development workloads ────────────────────────────────────────────────

    android=$(_peakload_rss 'qemu-system.*|Android/sdk/emulator')

    ios=$(_peakload_rss \
        'CoreSimulator|Simulator.app|simruntime')

    chrome=$(_peakload_rss 'Google Chrome')

    zed=$(_peakload_rss \
        'Zed.app|Application Support/Zed|/kilo$|/opencode$')

    vscode=$(_peakload_rss \
        'Visual Studio Code|Code Helper')

    vm=$(_peakload_rss \
        'VirtualMachine.xpc|Docker|com.docker|colima|lima')


    # ── Render dashboard ─────────────────────────────────────────────────────

    echo ""

    printf "${_PL_CYAN}"
    echo "╭────────────────────────────── PEAKLOAD ──────────────────────────────╮"
    printf "${_PL_RESET}"

    _peakload_row \
        "HEADROOM" \
        "${headroom}% · ${state}" \
        "$headroom_color"

    _peakload_row \
        "MEMORY" \
        "$physmem" \
        "$_PL_BLUE"

    _peakload_row \
        "SWAP" \
        "${swap_display} · ${swap_pct}%" \
        "$swap_color"

    printf "${_PL_CYAN}"
    echo "├──────────────────────────────────────────────────────────────────────┤"
    printf "${_PL_RESET}"

    _peakload_row \
        "LOCAL LLM" \
        "$llm_display" \
        "$llm_color"

    _peakload_row \
        "ANDROID" \
        "$android" \
        "$(_peakload_mem_color "$android")"

    _peakload_row \
        "iOS SIM" \
        "$ios" \
        "$(_peakload_mem_color "$ios")"

    _peakload_row \
        "CHROME" \
        "$chrome" \
        "$(_peakload_mem_color "$chrome")"

    _peakload_row \
        "ZED + AGENTS" \
        "$zed" \
        "$(_peakload_mem_color "$zed")"

    _peakload_row \
        "VS CODE" \
        "$vscode" \
        "$(_peakload_mem_color "$vscode")"

    _peakload_row \
        "VM / DOCKER" \
        "$vm" \
        "$(_peakload_mem_color "$vm")"

    printf "${_PL_CYAN}"
    echo "╰──────────────────────────────────────────────────────────────────────╯"
    printf "${_PL_RESET}"

    echo ""
}


# ── Public command ─────────────────────────────────────────────────────────────

peakload() {

    if [[ "$1" == "watch" ]]; then

        while true; do

            clear

            _peakload_once

            printf "  ${_PL_DIM}Refreshing every 2 seconds · Ctrl+C to stop${_PL_RESET}\n"
            echo ""

            sleep 2

        done

    else

        _peakload_once

    fi
}


# ── Shortcuts ─────────────────────────────────────────────────────────────────

alias pl='peakload'
alias plw='peakload watch'

# ╔══════════════════════════════════════════════════════════════════════════════════════════╗
# ║ END  /  TH3ERV ZSH COMMAND CENTER                                                        ║
# ╠══════════════════════════════════════════════════════════════════════════════════════════╣
# ║ Reload after editing with: source ~/.zshrc                                               ║
# ╚══════════════════════════════════════════════════════════════════════════════════════════╝export PATH="/opt/homebrew/opt/node@24/bin:$PATH"
