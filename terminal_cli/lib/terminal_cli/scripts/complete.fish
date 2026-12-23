# fish completion for PROGRAM

function FUNCTION_complete
    set -l words (commandline -opc) (commandline -ct)
    set -l lines ($words[1] __complete $words[2..-1] 2>/dev/null)
    set -l typed $words[-1]
    for line in $lines
        switch $line
            case :none
            case :files
                set -l lead ""
                if string match -qr '^--[^=]*=' -- $typed
                    set lead (string replace -r '=.*' '=' -- $typed)
                    set typed (string replace -r '^[^=]*=' '' -- $typed)
                end
                for path in (__fish_complete_path "$typed")
                    echo -- "$lead$path"
                end
            case '*'
                echo -- $line
        end
    end
end

complete -c PROGRAM -f -a '(FUNCTION_complete)'
