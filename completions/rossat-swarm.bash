# bash completion for rossat-swarm

_rossat_swarm()
{
    local cur=${COMP_WORDS[COMP_CWORD]} prev=${COMP_WORDS[COMP_CWORD-1]}
    local pages="settings buttons illumination advanced"
    COMPREPLY=()
    if [[ $prev == --page ]]; then
        COMPREPLY=($(compgen -W "$pages" -- "$cur"))
    elif [[ $prev == "=" && ${COMP_WORDS[COMP_CWORD-2]} == --page ]]; then
        COMPREPLY=($(compgen -W "$pages" -- "$cur"))
    elif [[ $cur == "=" && $prev == --page ]]; then
        COMPREPLY=($(compgen -W "$pages" -- ""))
    else
        COMPREPLY=($(compgen -W "--page --minimized --help" -- "$cur"))
    fi
}

complete -F _rossat_swarm rossat-swarm
