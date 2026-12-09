# Start the prompt at the bottom of the window (runs before instant prompt).
# Row the prompt lands on (clamped to the last row in smaller windows).
typeset -g PROMPT_ROW=40
[[ -o interactive && -t 1 ]] && printf '\e[%d;1H' $PROMPT_ROW
typeset -g _prompt_size="$LINES:$COLUMNS"  # size the instant prompt was drawn at

# Powerlevel10k instant prompt (keep near the top of ~/.zshrc)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""  # prompt comes from Powerlevel10k (below)

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# fnm
FNM_PATH="/opt/homebrew/opt/fnm/bin"
if [ -d "$FNM_PATH" ]; then
  eval "$(fnm env --shell zsh)"
fi
export PATH="$HOME/.local/bin:$PATH"

# Prompt: Powerlevel10k (run `p10k configure` to restyle)
source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ── Keep the prompt at the bottom of the window ──
# After clearing (`clear`, Ctrl+L, and WezTerm's Cmd+K which sends Ctrl+L)
alias clear='command clear && printf "\e[%d;1H" $PROMPT_ROW'
_clear_to_bottom() { command clear; printf '\e[%d;1H' $PROMPT_ROW; zle reset-prompt }
zle -N _clear_to_bottom
bindkey '^L' _clear_to_bottom
# If the window is resized before the first command (e.g. AeroSpace tiling a
# freshly opened window), clear and redraw the prompt on the new last row.
typeset -g _prompt_fresh=1
_prompt_not_fresh() { _prompt_fresh=0 }
autoload -Uz add-zsh-hook
add-zsh-hook preexec _prompt_not_fresh
# Right before each prompt: on a fresh window jump to the last row; otherwise,
# if a program left the cursor higher up (e.g. a TUI like `claude` clearing
# itself on exit), scroll the screen contents down so the prompt sits at the bottom.
_prompt_to_bottom() {
  if (( _prompt_fresh )); then
    # Resized while .zshrc loaded (AeroSpace tiling): the instant prompt got rewrapped,
    # so wipe it; the real prompt is drawn right after, in the same synchronized frame
    if [[ "$LINES:$COLUMNS" != $_prompt_size ]]; then
      printf '\e[?2026h\e[2J\e[%d;1H' $PROMPT_ROW; _prompt_size="$LINES:$COLUMNS"
    else
      printf '\e[%d;1H' $PROMPT_ROW
    fi
    return
  fi
  local target=$(( LINES < PROMPT_ROW ? LINES : PROMPT_ROW )) resp row col
  print -n '\e[6n' > /dev/tty
  read -rs -t 0.3 -d R resp < /dev/tty || return
  resp=${resp##*\[}; row=${resp%%;*}; col=${resp##*;}
  [[ $row == <-> && $col == <-> ]] || return
  # Scroll + cursor move inside a synchronized update (ended in _prompt_sync_end,
  # after the other precmd hooks) so WezTerm paints it as a single frame
  (( row < target )) && printf '\e[?2026h\e[%dT\e[%d;%dH' $(( target - row )) $target $col
}
_prompt_sync_end() { printf '\e[?2026l' }
# Run first among precmd hooks (before p10k/OMZ work) so the jump happens ASAP
precmd_functions=(_prompt_to_bottom ${precmd_functions:#_prompt_to_bottom} _prompt_sync_end)
# Fresh window resized (AeroSpace tiling it): WezTerm rewraps the old prompt line,
# so clear and redraw on the last row, as one synchronized frame
_prompt_redraw_if_resized() {
  (( _prompt_fresh )) && [[ "$LINES:$COLUMNS" != $_prompt_size ]] || return 0
  _prompt_size="$LINES:$COLUMNS"
  printf '\e[?2026h\e[2J\e[%d;1H' $PROMPT_ROW
  zle reset-prompt
  zle -R
  printf '\e[?2026l'
}
# While editing: on SIGWINCH. Just before editing starts: catches a resize that
# landed between precmd and the line editor starting (when the trap can't redraw)
TRAPWINCH() { zle && zle _prompt_redraw_if_resized }
zle -N _prompt_redraw_if_resized
autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-init _prompt_redraw_if_resized

# File listings with icons
alias ls='lsd'
alias ll='lsd -l'
alias la='lsd -la'
alias lt='lsd --tree'
