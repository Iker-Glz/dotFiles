# ~/.zshrc — linked from dotFiles/home/.zshrc
# Reload after editing:  source ~/.zshrc

# ── PATH & editor ───────────────────────────────────────────────────
typeset -U path
path=(~/.local/bin $path)

export EDITOR=nano          # terminal editor for git commit messages etc. (easy to use)
export VISUAL=$EDITOR

# ── History ─────────────────────────────────────────────────────────
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
setopt AUTO_CD                  # type a folder name to cd into it
setopt INTERACTIVE_COMMENTS     # allow # comments in the terminal

# ── Tab completion ──────────────────────────────────────────────────
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select                         # arrow keys in the menu
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'     # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ── Keys: behave like Windows Terminal / VS Code ────────────────────
bindkey -e
bindkey '^[[1;5D' backward-word         # Ctrl+Left
bindkey '^[[1;5C' forward-word          # Ctrl+Right
bindkey '^H'      backward-kill-word    # Ctrl+Backspace
bindkey '^[[3;5~' kill-word             # Ctrl+Delete
bindkey '^[[3~'   delete-char           # Delete
bindkey '^[[H'    beginning-of-line     # Home
bindkey '^[OH'    beginning-of-line
bindkey '^[[F'    end-of-line           # End
bindkey '^[OF'    end-of-line
# Up/Down: search history for commands starting with what you've typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# ── Aliases ─────────────────────────────────────────────────────────
if (( $+commands[eza] )); then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -l --icons=auto --git --group-directories-first'
    alias la='eza -la --icons=auto --git --group-directories-first'
    alias tree='eza --tree --level=2 --icons=auto'
fi
alias grep='grep --color=auto'
alias cls='clear'                 # the Windows habit
alias open='xdg-open'             # open a file/folder with its default app
alias update='yay -Syu'           # update everything (snapper takes a snapshot first)

# ── yazi: type  y  to browse files; when you quit, the terminal cds there ──
y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
    command rm -f -- "$tmp"
}

# ── FRC / WPILib ────────────────────────────────────────────────────
# These run ./gradlew with WPILib's JDK (the same one WPILib's VS Code uses),
# so you don't need to set JAVA_HOME yourself. Run them inside a robot project.
#   frc-build    build the code
#   frc-deploy   build + deploy to the robot (be connected to it first)
#   frc-sim      run the simulator (Java projects)
#   frc-java     point JAVA_HOME at WPILib's JDK for this terminal

_wpilib_jdk() {   # newest ~/wpilib/<year>/jdk
    local -a jdks=(~/wpilib/*/jdk(N/On))
    (( $#jdks )) && print -r -- $jdks[1]
}

_frc_gradle() {
    if [[ ! -x ./gradlew ]]; then
        print -u2 "No ./gradlew here, cd into your robot project first."
        return 1
    fi
    local jdk=$(_wpilib_jdk)
    if [[ -n $jdk ]]; then
        JAVA_HOME=$jdk ./gradlew "$@"
    else
        ./gradlew "$@"
    fi
}

frc-build()  { _frc_gradle build "$@" }
frc-deploy() { _frc_gradle deploy "$@" }
frc-sim()    { _frc_gradle simulateJava "$@" }
frc-java() {
    local jdk=$(_wpilib_jdk)
    if [[ -z $jdk ]]; then
        print -u2 "WPILib isn't installed in ~/wpilib yet."
        return 1
    fi
    export JAVA_HOME=$jdk
    print "JAVA_HOME=$jdk"
}

# ── Tools (each line is skipped if the program isn't installed) ─────
(( $+commands[fzf] ))      && source <(fzf --zsh)              # Ctrl+R history search, Ctrl+T files, Alt+C folders
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"        # z <part of a folder name> jumps there
(( $+commands[starship] )) && eval "$(starship init zsh)"      # the prompt (config: ~/.config/starship.toml)

# ── Plugins from pacman (syntax highlighting must be last) ──────────
for plugin in \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
    [[ -r $plugin ]] && source $plugin
done
unset plugin
# Autosuggestions: grey text from your history, press → (Right) or End to accept
