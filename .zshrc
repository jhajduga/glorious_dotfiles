
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(git sudo history zsh-autosuggestions)

source $ZSH/oh-my-zsh.sh



# 
# Aliasys
# 



# Generic command adaptations
alias grep='() { $(whence -p grep) -c --color=auto $@ }'
alias lsg='ll | grep'
alias qwe="clear"
alias ls='LC_COLLATE="C.UTF-8" ls -Alh --group-directories-first --color=auto'
alias kill='kill -9'

alias tilix="st"



## GIT
alias clone='git clone'
alias gc='git commit -m'
alias gk='git checkout'
alias gs='git status -sb'
alias pull='git pull'
alias push='git push; git push --tags'
alias gb='git branch'
alias stash='git stash'


function fcat() {
  local dir="${1:-$(pwd)}"  # Use provided directory or default to current directory

  local file=$(find "$dir" -type f | fzf -e --preview 'bat --color=always {}')
  if [[ -n "$file" ]]; then
    bat "$file"  --color=always {}
  else
    echo "No file selected."
  fi
}




# set PATH so it includes /usr/local/go/bin if it exists
if [ -d "/usr/local/go/bin" ] ; then
    PATH="/usr/local/go/bin:$PATH"
fi

# Add GOPATH to PATH if it exists
if [ -d "$HOME/go/bin" ] ; then
    PATH="$HOME/go/bin:$PATH"
fi



# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh



if [ ! -d /mnt/wsl/Alma ]; then
  mkdir /mnt/wsl/Alma
fi

if [ -d /mnt/wsl/Alma ]; then
  wsl.exe -d AlmaLinuxOS-9 -u root mount --bind / /mnt/wsl/Alma/
fi





# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/home/jackie/miniforge3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/home/jackie/miniforge3/etc/profile.d/conda.sh" ]; then
        . "/home/jackie/miniforge3/etc/profile.d/conda.sh"
    else
        export PATH="/home/jackie/miniforge3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<


export EDITOR=nano
export VISUAL=nano

