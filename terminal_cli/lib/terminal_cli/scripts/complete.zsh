#compdef PROGRAM
# zsh completion for PROGRAM

FUNCTION() {
    local line kind value about
    local -a found

    while IFS= read -r line; do
        case "$line" in
            :files | :none) kind="$line" ;;
            *)
                # A colon ends the word in _describe, so escape the ones inside it.
                value="${line%%$'\t'*}"
                about=""
                [[ "$line" == *$'\t'* ]] && about="${line#*$'\t'}"
                found+=("${value//:/\\:}${about:+:$about}")
                ;;
        esac
    done < <("${(Q)words[1]/#\~/$HOME}" __complete "${(Q)words[@]:1:$((CURRENT - 1))}" 2>/dev/null)

    (( ${#found} )) && _describe -V 'PROGRAM' found
    if [[ "$kind" == ":files" ]]; then
        [[ "$PREFIX" == --*=* ]] && compset -P '*='
        _files
    fi
}

if [[ "${funcstack[1]}" == "FUNCTION" ]]; then
    FUNCTION "$@"
else
    compdef FUNCTION PROGRAM
fi
