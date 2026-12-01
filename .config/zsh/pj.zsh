# Pick a Git repository root and create or return to its tmux session.
# Searches from /. Override with PJ_ROOTS=(...).
pj() {
    emulate -L zsh

    local tool dir session first_window window
    local -a roots
    for tool in fd fzf tmux; do
        if ! (( $+commands[$tool] )); then
            print -u2 "pj: missing command: $tool"
            return 1
        fi
    done

    if (( ${#PJ_ROOTS[@]} )); then
        roots=("${PJ_ROOTS[@]}")
    else
        roots=(/)
    fi
    if (( ! ${#roots} )); then
        print -u2 'pj: no search directories found'
        return 1
    fi

    # Process substitution keeps scanner completion from resetting fzf's terminal mode.
    dir=$(
        command fzf --read0 --print0 --no-multi --height=80% --layout=reverse \
            --prompt='project > ' --query="$*" \
            --header='Git project roots | Enter: open tmux session | Esc: cancel' < <(
            command fd --type d --type f --hidden --no-ignore --absolute-path --print0 \
                --prune --exclude node_modules --exclude .cache \
                --exclude .Trash --exclude .venv --exclude __pycache__ \
                --exclude Library --exclude /System --exclude /private \
                --exclude /dev --exclude /proc --exclude /sys \
                --exclude /usr --exclude /bin --exclude /sbin \
                --exclude /Applications '^\.git$' "${roots[@]}" |
            {
                local -A seen
                local parent nested
                while IFS= read -r -d $'\0' dir; do
                    # .git is a directory for repos and a file for Git worktrees.
                    dir=${dir%/}
                    dir=${dir:h}
                    # Hide nested repos such as plugins and submodules.
                    parent=${dir:h}
                    nested=0
                    while [[ "$parent" != "$dir" ]]; do
                        if [[ -e "$parent/.git" ]]; then
                            nested=1
                            break
                        fi
                        [[ "$parent" == / ]] && break
                        parent=${parent:h}
                    done
                    (( nested )) && continue
                    [[ -n "${seen[$dir]}" ]] && continue
                    seen[$dir]=1
                    printf '%s\0' "$dir"
                done
            }
        )
    ) || return 0
    dir=${dir%$'\0'}
    [[ -n "$dir" && -d "$dir" ]] || return 0
    dir=${dir:A}

    session=${dir:t}
    # tmux reserves dots and colons in session names.
    session=${session//[.:]/_}

    if ! command tmux has-session -t "=$session" 2>/dev/null; then
        # Match the terminal before splitting so attaching does not scale the
        # bottom pane away from its initial 10-row height.
        local -a session_size
        if [[ -n "$TMUX" ]]; then
            session_size=(-x - -y -)
        else
            session_size=(-x "${COLUMNS:-80}" -y "${LINES:-24}")
        fi
        first_window=$(command tmux new-session -d -P -F '#{window_id}' \
            "${session_size[@]}" -s "$session" -n nvim -c "$dir") || return
        command tmux send-keys -t "$first_window" 'nvim .' Enter || return
        command tmux split-window -v -d -l 10 \
            -t "$first_window" -c "$dir" || return

        window=$(command tmux new-window -d -P -F '#{window_id}' \
            -t "=$session:" -n claude -c "$dir") || return
        command tmux send-keys -t "$window" claude Enter || return

        window=$(command tmux new-window -d -P -F '#{window_id}' \
            -t "=$session:" -n codex -c "$dir") || return
        command tmux send-keys -t "$window" codex Enter || return

        command tmux new-window -d -t "=$session:" -n shell -c "$dir" || return
        command tmux select-window -t "$first_window" || return
    fi

    if [[ -n "$TMUX" ]]; then
        command tmux switch-client -t "=$session"
    else
        command tmux attach-session -t "=$session"
    fi
}
