# ~/.zshrc — linked from dotFiles/home/.zshrc
# Reload after editing:  source ~/.zshrc

# ── PATH & editor ───────────────────────────────────────────────────
typeset -U path
path=(~/.local/bin $path)

export EDITOR=nvim          # terminal editor for git commit messages, yazi, sudoedit... (nano is still installed)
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
# Run these inside a robot project. They use the Java of the WPILib version your project
# is made for, so you don't need to set JAVA_HOME yourself (see bin/frc-gradle).
#   frc-build    build the code
#   frc-deploy   build + deploy to the robot (be connected to it first)
#   frc-sim      run the simulator
#   frc-java     point JAVA_HOME at WPILib's JDK for this terminal
# Installing and updating things:
#   frc-install      WPILib, FIRST Driver Station, Choreo and WPI Emulator
#   frc-vendordeps   Phoenix 6 and ChoreoLib in the project you're in

frc-build()  { frc-gradle build "$@" }
frc-deploy() { frc-gradle deploy "$@" }
frc-sim()    { frc-gradle sim "$@" }
frc-java() {
    local jdk
    jdk=$(frc-gradle --jdk) || return 1
    export JAVA_HOME=$jdk
    print "JAVA_HOME=$jdk"
}

# ── Tools (each line is skipped if the program isn't installed) ─────
# fzf in Catppuccin Mocha. It has no background colour, so it's see-through like kitty
export FZF_DEFAULT_OPTS="
    --color=fg:#cdd6f4,fg+:#cdd6f4,bg+:#313244,hl:#f38ba8,hl+:#f38ba8,selected-bg:#45475a
    --color=prompt:#cba6f7,info:#cba6f7,pointer:#f5e0dc,spinner:#f5e0dc,marker:#b4befe
    --color=header:#f38ba8,label:#cdd6f4,border:#6c7086"
(( $+commands[fzf] ))      && source <(fzf --zsh)              # Ctrl+R history search, Ctrl+T files, Alt+C folders
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"        # z <part of a folder name> jumps there
(( $+commands[starship] )) && eval "$(starship init zsh)"      # the prompt (config: ~/.config/starship.toml)

# ── Plugins from pacman (syntax highlighting must be the last one) ──
for plugin in \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
    [[ -r $plugin ]] && source $plugin
done
unset plugin
# Autosuggestions: grey text from your history, press → (Right) or End to accept

# ── New kitty window: go to ~/XD, then show system info and files ───
# Like .bashrc does in Git Bash on Windows. Add your own commands after `ls`.
# Tabs, splits and VS Code's terminal skip this and stay in the folder they were opened in.
if [[ $KITTY_WINDOW_ID == 1 && $PPID == $KITTY_PID ]]; then   # first shell of a new window
    if [[ $PWD == $HOME ]]; then                              # not opened in a specific folder
        for folder in ~/XD ~/xd; do
            [[ -d $folder ]] && cd $folder && break
        done
        unset folder
    fi
    if (( $+commands[fastfetch] )); then                      # colours: ~/.config/fastfetch/config.jsonc
        if (( COLUMNS >= 100 && LINES >= 32 )); then
            fastfetch
        else
            fastfetch -c ~/.config/fastfetch/small.jsonc      # small window: the full one would be cut off
        fi
    fi
    ls
fi
