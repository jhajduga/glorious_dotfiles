##### ─────────────────── P10K instant prompt (zostaw na górze) ─────────────────── #####
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

##### ─────────────────────────── Oh My Zsh + pluginy ─────────────────────────── #####
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Uwaga: zsh-syntax-highlighting najlepiej ładować jako ostatni plugin OMZ.
plugins=(git sudo history zsh-autosuggestions fzf-tab zsh-syntax-highlighting)

source "$ZSH/oh-my-zsh.sh"
unset ZSH_AUTOSUGGEST_USE_ASYNC

# Emacs-mode (bez vi-mode)
bindkey -e

# Pokaż pliki ukryte w completion (w tym fzf-tab)
setopt GLOB_DOTS

# Historia: większa, bez duplikatów, współdzielona
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY
setopt SHARE_HISTORY

##### ───────────────────────────── fzf-tab (podglądy) ─────────────────────────── #####
# Dopasowania: case-insensitive + separatory . _ -
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=** r:|=**'
zstyle ':completion:*' menu no

# globalny preview: katalog → ls, plik → bat/file
zstyle ':fzf-tab:complete:*' fzf-preview \
  '([[ -d $realpath ]] && ls --color=always -lah --group-directories-first "$realpath") || (bat --style=numbers --color=always --line-range=:200 "$realpath" 2>/dev/null || file --brief --mime "$realpath")'

# cd: podgląd zawartości katalogu
zstyle ':fzf-tab:complete:cd:*' fzf-preview \
  'ls --color=always -lah --group-directories-first "$realpath"'

# git checkout: log gałęzi
zstyle ':fzf-tab:complete:git-checkout:*' fzf-preview \
  'git log --graph --decorate --oneline --color=always -n 20 -- $(echo $word) 2>/dev/null'

# git add: diff albo podgląd pliku
zstyle ':fzf-tab:complete:git-add:*' fzf-preview \
  'git diff --color=always -- "$realpath" 2>/dev/null || bat --style=numbers --color=always "$realpath" 2>/dev/null'

# kill/ps: podgląd komendy procesu po PID
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview \
  '[[ $group == "[process ID]" ]] && ps --pid="$word" -o pid,ppid,cmd --no-headers -ww'
zstyle ':fzf-tab:complete:(kill|ps):*' fzf-flags --preview-window=down:3:wrap

# systemctl: status usługi (ucięty do 120 linii)
zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview \
  'SYSTEMD_COLORS=1 systemctl status "$word" 2>/dev/null | sed -n "1,120p"'

# zmienne środowiskowe: pokaż wartość
zstyle ':fzf-tab:complete:(-command-|-parameter-|-brace-parameter-|export|unset|expand):*' \
  fzf-preview 'print -r -- ${(P)word}'

# tldr (jeśli zainstalowany): skrócone manuale
zstyle ':fzf-tab:complete:tldr:argument-1' fzf-preview \
  'tldr --color always "$word" 2>/dev/null | sed -n "1,150p"'

# bindy w oknie fzf
zstyle ':fzf-tab:*' fzf-bindings 'ctrl-a:select-all,ctrl-d:deselect-all,ctrl-space:toggle,alt-p:toggle-preview'

##### ───────────────────────────── FZF ustawienia ────────────────────────────── #####
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git 2>/dev/null || find . -type f 2>/dev/null'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS='--height 45% --layout=reverse --border --info=inline'

# keybindings fzf: Ctrl-R (historia), Ctrl-T (pliki), Alt-C (cd)
for kb in \
  /usr/share/fzf/key-bindings.zsh \
  /usr/local/share/fzf/key-bindings.zsh \
  ~/.fzf.zsh
do [[ -f "$kb" ]] && source "$kb" && break; done

##### ───────────────────────────── Fuzzy helpers ─────────────────────────────── #####
# ff — wybór pliku i otwarcie w code/$EDITOR
ff() {
  local f
  f=$(eval "$FZF_DEFAULT_COMMAND" | fzf --preview 'bat --color=always --style=numbers {} 2>/dev/null || file -b {}') || return
  if command -v code >/dev/null 2>&1; then code "$f"; else "${EDITOR:-nano}" "$f"; fi
}

# cdf — fuzzy cd do katalogu
cdf() {
  local p
  p=$(fd --type d --hidden --follow --exclude .git 2>/dev/null || find . -type d 2>/dev/null | fzf --preview 'ls --color=always -lah {}') || return
  cd -- "$p"
}

# fcat — wybierz plik i pokaż w bat
fcat() {
  local dir="${1:-$PWD}" file
  file=$(find "$dir" -type f 2>/dev/null | fzf -e --preview 'bat --color=always {}') || return 0
  bat --color=always "$file"
}

# gstashf — wybór stash z podglądem i apply
gstashf() {
  local s
  s=$(git stash list | fzf --preview 'git stash show -p --color=always {1}') || return
  git stash apply "$(echo "$s" | cut -d: -f1)"
}

# gcof — checkout gałęzi z podglądem logu
gcof() {
  local b
  b=$(git for-each-ref --format='%(refname:short)' refs/heads | fzf --preview 'git log --graph --decorate --oneline --color=always -n 30 -- {}') || return
  git checkout "$b"
}

# extract — rozpakuj „cokolwiek”
extract() {
  [[ -f "$1" ]] || { echo "Użycie: extract <plik>"; return 1; }
  case "$1" in
    *.tar.bz2) tar xjf "$1" ;;
    *.tar.gz)  tar xzf "$1" ;;
    *.tar.xz)  tar xJf "$1" ;;
    *.tar.zst) unzstd <"$1" | tar xf - ;;
    *.tbz2)    tar xjf "$1" ;;
    *.tgz)     tar xzf "$1" ;;
    *.zip)     unzip "$1" ;;
    *.rar)     unrar x "$1" ;;
    *.7z)      7z x "$1" ;;
    *)         echo "Nieznany format: $1"; return 2 ;;
  esac
}

# h — przeglądaj historię przez fzf
alias h='history | fzf --preview "echo {}" --preview-window=down,3'

# fkill — wybierz proces(y) i zabij (DOMYŚLNIE SIGTERM 15)
fkill() {
  local pid sig="${1:-15}"
  pid=$(ps -ef | sed 1d | fzf -m --header="Wybierz proces(y) do kill -${sig}" \
        --preview 'echo {}' --preview-window=down,3 | awk '{print $2}') || return
  [[ -n "$pid" ]] && echo "$pid" | xargs -r kill -"${sig}"
}

# bak — szybki backup pliku (plik -> plik.bak-YYYYmmdd-HHMMSS)
bak() { [[ -f "$1" ]] || { echo "Użycie: bak <plik>"; return 1; }; cp -a -- "$1" "${1}.bak-$(date +%Y%m%d-%H%M%S)"; }

# dua — rozmiary katalogów posortowane
dua() { du -sh -- "${@:-.}"/* 2>/dev/null | sort -h; }

# ports / myip / weather — sieciówki
alias ports='ss -tulanp || netstat -tulanp'
alias myip='curl -s ifconfig.me || curl -s ipinfo.io/ip'
alias weather='curl -s "wttr.in/Krakow?lang=pl"'

# ── packdir+ — rozbudowane pakowanie katalogów/plików ──────────────────────────
# Użycie:
#   packdir            # spakuje bieżący katalog   → <cwd>.tar.gz
#   packdir foo bar    # każdy osobno              → foo.tar.gz, bar.tar.gz
#   packdir -o out -n nazwapaczki src/            # nazwana paczka do katalogu out/
#   packdir -e '.git' -e 'node_modules' proj/     # z wykluczeniami
#   packdir -Z ...     # zstd (.tar.zst), -J → xz (.tar.xz), -j → bzip2 (.tar.bz2), domyślnie gzip (pigz jeśli jest)
packdir() {
  emulate -L zsh
  set -o pipefail
  local out="." name="" comp="gz" -a excludes
  while getopts "o:n:e:jJZz" opt; do
    case "$opt" in
      o) out="$OPTARG" ;;
      n) name="$OPTARG" ;;
      e) excludes+=("$OPTARG") ;;
      j) comp="bz2" ;;
      J) comp="xz" ;;
      Z) comp="zst" ;;
      z) comp="gz" ;;
    esac
  done
  shift $((OPTIND-1))
  mkdir -p -- "$out"

  # wybór kompresora
  local tarflag gzipper
  case "$comp" in
    gz)
      tarflag="z"
      gzipper="$(command -v pigz || command -v gzip)"
      ;;
    bz2) tarflag="j" ;;
    xz)  tarflag="J" ;;
    zst) tarflag="" ;;  # zstd przez --use-compress-program
  esac

  # brak argumentów → bieżący katalog
  if (( $# == 0 )); then
    set -- "$PWD"
  fi

  local target dir base parent outname
  for target in "$@"; do
    target="${target%/}"
    if [[ -d "$target" ]]; then
      dir="$target"
      base="${name:-${dir##*/}}"
      parent="$(realpath "$(dirname "$dir")")"
      outname="${out%/}/${base}.tar.${comp/ gz/gz}"
      echo "Pakuję katalog: $dir → $outname"
      if [[ "$comp" == "zst" ]]; then
        tar -C "$parent" --exclude-vcs $(printf -- "--exclude=%q " "${excludes[@]}") -c "$base" \
          --use-compress-program="zstd -19 -T0" > "$outname"
      else
        TAR_OPTIONS= tar -C "$parent" --exclude-vcs $(printf -- "--exclude=%q " "${excludes[@]}") -c${tarflag}f "$outname" "$base" ${gzipper:+--use-compress-program="$gzipper"}
      fi
    else
      # pojedynczy plik
      base="${name:-${target##*/}}"
      outname="${out%/}/${base}.tar.${comp/ gz/gz}"
      echo "Pakuję plik: $target → $outname"
      if [[ "$comp" == "zst" ]]; then
        tar -c --transform "s|^|/|" --use-compress-program="zstd -19 -T0" -f - -- "$target" > "$outname"
      else
        TAR_OPTIONS= tar -c${tarflag}f "$outname" -- "$target" ${gzipper:+--use-compress-program="$gzipper"}
      fi
    fi
    echo "✓ Utworzono: $outname"
  done
}

##### ───────────────────────────── Aliasy i ls/eza ───────────────────────────── #####
alias grep='command grep --color=auto'
alias qwe='clear'
# eza preferowane; fallback do ls
if command -v eza >/dev/null 2>&1; then
  alias ls='eza -lahg --group-directories-first --git --icons --color=always'
  alias ll='eza -lhg  --group-directories-first --git --icons --color=always'
  alias la='eza -Ahg  --group-directories-first --git --icons --color=always'
  alias lt='eza -lahg --tree --level=2 --icons --git --color=always'
  alias lta='eza -lahg --tree --icons --git --color=always'
else
  alias ls='LC_COLLATE="C.UTF-8" ls -Alh --group-directories-first --color=auto'
  alias ll='ls -lh'
  alias la='ls -A'
fi
alias lsg='ll | grep'
alias panel='xfce4-panel --restart'
# VS Code insiders preferowany
command -v code-insiders >/dev/null 2>&1 && alias code='code-insiders'

## Git aliasy
alias clone='git clone'
alias gc='git commit -m'
alias gk='git checkout'
alias gs='git status -sb'
alias pull='git pull'
alias push='git push; git push --tags'
alias gb='git branch'
alias stash='git stash'

##### ───────────────────────────── Trash-CLI + wrapper na rm ──────────────────── #####
# Oryginalne rm dostępne zawsze jako: realrm
alias realrm='command rm'

# rm → trash-put (obsługa -r/-R/-d, -f, -i, --). Z bezpiecznikami.
rm() {
  emulate -L zsh
  command -v trash-put >/dev/null 2>&1 || { echo "rm: wymagane trash-cli (trash-put)"; return 3; }

  local force=0 interactive=0
  local -a paths=()
  local a
  for a in "$@"; do
    case "$a" in
      --) shift; paths+=("$@"); break ;;
      -f) force=1 ;;
      -i) interactive=1 ;;
      -r|-R|-d) ;;             # katalogi OK dla trash-put
      -[!-]*)
        local c; for c in ${(s::)${a#-}}; do
          case "$c" in f) force=1 ;; i) interactive=1 ;; r|R|d) ;; esac
        done
        ;;
      -h|--help) echo "Użycie: rm [opcje] pliki...  (przekierowane do trash-put)"; return 0 ;;
      -*) ;;                    # inne długie opcje ignorujemy
      *) paths+=("$a") ;;
    esac
  done
  (( ${#paths} )) || { echo "rm: missing operand" >&2; return 1; }

  # blokada krytycznych ścieżek
  local p
  for p in "${paths[@]}"; do
    case "$p" in
      "/"|"/."|"/.."|"/bin"|"/boot"|"/dev"|"/etc"|"/proc"|"/root"|"/run"|"/sys"|"/usr"|"/var")
        echo "⚠️  Odmowa: krytyczna ścieżka: $p"; return 2 ;;
    esac
  done

  # -i prosi o potwierdzenie (chyba że -f)
  if (( interactive && ! force )); then
    printf "Przenieść do kosza %d element(ów)? [y/N] " ${#paths}; read -r a
    [[ "$a" == [Yy]* ]] || return 0
  fi

  trash-put -- "${paths[@]}"
}

# Lista kosza z podglądem
rmlistf() {
  trash-list \
  | nl -w1 -s $'\t' \
  | fzf --multi --ansi --header $'⤷ Filtruj • TAB=multi • ENTER=wyjdź' \
        --prompt='trash> ' \
        --preview 'dt=$(echo {}|cut -f2- | awk "{print \$1\" \"\$2}"); p=$(echo {}|cut -f3-); printf "Data: %s\nŚcieżka:\n  %s\n" "$dt" "$p"' \
        --preview-window=down,8,wrap
}

# Przywracanie wybranych wpisów
rmrestoref() {
  local selection
  selection=$(
    trash-list \
    | nl -w1 -s $'\t' \
    | fzf --multi --ansi --header $'⤷ Wybierz do PRZYWRÓCENIA • TAB=multi • ENTER=przywróć' \
          --prompt='restore> ' \
          --preview 'p=$(echo {}|cut -f3-); printf "Przywrócić:\n  %s\n" "$p"' \
          --preview-window=down,8,wrap
  ) || return 0
  echo "$selection" | awk '{print $1}' | while read -r idx; do
    printf '%s\n' "$idx" | trash-restore
  done
}

# Opróżnianie kosza >N dni (domyślnie 30)
rmemptyf() {
  local days="${1:-30}"
  read -r "ans?Opróżnić kosz ze wszystkiego starszego niż ${days} dni? [y/N] "
  [[ "$ans" == [Yy]* ]] && trash-empty "$days"
}

##### ───────────────────────────── zoxide (sprytne cd) ───────────────────────── #####
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
  alias cd='z'
fi

##### ───────────────────────────── PATH i Go ──────────────────────────────── #####
# Go (jeśli istnieje)
[[ -d /usr/local/go/bin ]] && PATH="/usr/local/go/bin:$PATH"
[[ -d "$HOME/go/bin"     ]] && PATH="$HOME/go/bin:$PATH"

# Lokalny bin
export PATH="$HOME/.local/bin:$PATH"

##### ───────────────────────────── Powerlevel10k config ───────────────────────── #####
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

##### ───────────────────────────── Conda/Mamba (hook) ────────────────────────── #####
# wykryj instalację (mambaforge/miniforge/conda) bez twardych ścieżek
for f in "$HOME/mambaforge" "$HOME/miniforge3" "$HOME/miniforge" "$HOME/conda"; do
  [[ -d "$f" ]] && export CONDA_HOME="$f" && break
done

# preferuj nowy hook Mamby (2.0+), fallback do conda hook
if command -v mamba >/dev/null 2>&1; then
  export MAMBA_ROOT_PREFIX="${MAMBA_ROOT_PREFIX:-${CONDA_HOME:-$HOME/miniforge3}}"
  eval "$(mamba shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX")"
elif [[ -n "$CONDA_HOME" ]] && [[ -x "$CONDA_HOME/bin/conda" ]]; then
  __conda_setup="$("$CONDA_HOME/bin/conda" 'shell.zsh' 'hook' 2>/dev/null)" || true
  [[ -n "$__conda_setup" ]] && eval "$__conda_setup"
  unset __conda_setup
fi

# Twoje środowisko: wywołuj ręcznie gdy potrzebujesz
g4env() {
  if command -v mamba >/dev/null 2>&1; then
    mamba activate g4rt_devel
  else
    conda activate g4rt_devel
  fi
  export PATH="$PATH:$HOME/.local/bin"
  echo "✓ Aktywne środowisko: g4rt_devel"
}

##### ───────────────────────────── Terminal/kolory ───────────────────────────── #####
export TERM=xterm-256color
export EDITOR=nano
export VISUAL=nano
export COLORTERM=truecolor

# Debian/Ubuntu zgodność nazw (opcjonalnie)
command -v bat >/dev/null 2>&1   || alias bat=batcat
command -v fd  >/dev/null 2>&1   || alias fd=fdfind

