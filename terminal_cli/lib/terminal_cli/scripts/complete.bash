# bash completion for PROGRAM

FUNCTION_complete() {
    local rest="${COMP_LINE:0:COMP_POINT}" words=() lines line kind="" index word tab=$'\t'
    COMPREPLY=()

    # Bash splits words at = and : too. Put those that had no space between them back together.
    for ((index = 0; index <= COMP_CWORD; index++)); do
        word="${COMP_WORDS[index]}"
        if [[ $index -gt 0 && $rest != [[:space:]]* ]]; then
            [[ $index -eq $COMP_CWORD ]] && word="$rest"
            words[-1]+="$word"
        else
            rest="${rest#"${rest%%[![:space:]]*}"}"
            [[ $index -eq $COMP_CWORD ]] && word="$rest"
            words+=("$word")
        fi
        rest="${rest#"$word"}"
    done
    local typed="${words[-1]}"

    mapfile -t lines < <("${words[0]/#\~/$HOME}" __complete "${words[@]:1}" 2>/dev/null)
    for line in "${lines[@]}"; do
        case "$line" in
            :files | :none) kind="$line" ;;
            *) COMPREPLY+=("${line%%"$tab"*}") ;;
        esac
    done
    if [[ $kind == :files ]]; then
        local lead=""
        [[ $typed == --*=* ]] && lead="${typed%%=*}=" && typed="${typed#*=}"
        mapfile -t -O "${#COMPREPLY[@]}" COMPREPLY < <(compgen -f -P "$lead" -- "$typed")
        typed="$lead$typed"
        compopt -o filenames 2>/dev/null
    fi

    # Bash replaces only the part after the last = or :.
    if [[ $typed == *[=:]* ]]; then
        local whole="${typed%"${typed##*[=:]}"}" index
        for index in "${!COMPREPLY[@]}"; do
            COMPREPLY[index]="${COMPREPLY[index]#"$whole"}"
        done
    fi
    return 0
}

complete -F FUNCTION_complete PROGRAM
