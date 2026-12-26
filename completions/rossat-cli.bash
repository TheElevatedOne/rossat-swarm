# bash completion for rossat-cli

_rossat_cli()
{
    local cur=${COMP_WORDS[COMP_CWORD]} prev=${COMP_WORDS[COMP_CWORD-1]}
    local commands="list info profile show set buttons bind reset-buttons types macro direct dump shift-light calibrate tdcu engine backup restore"
    local effects="off fully-lit blinking breathing heartbeat color-cycle snake breathing-2 heartbeat-2 aimo colorwave"
    local types="unused click menu universal-scroll double-click shortcut disabled forward backward tilt-left tilt-right scroll-up scroll-down quicklaunch profile-cycle profile-up profile-down dpi-cycle dpi-up dpi-down windows-key open-driver open-player prev-track next-track play-pause stop mute volume-up volume-down macro timer timer-stop easyaim-1 easyaim-2 easyaim-3 easyaim-4 easyaim-5 easyshift easyshift-other easyshift-lock easyshift-all easyshift-lock-all brightness-up brightness-down"
    local buttons="1 2 3 4 5 6 7 8 9 10 11 12 shift+1 shift+2 shift+3 shift+4 shift+5 shift+6 shift+7 shift+8 shift+9 shift+10 shift+11 shift+12"
    COMPREPLY=()

    case $prev in
        -d|--device)
            COMPREPLY=($(compgen -W "$(compgen -G '/dev/hidraw*')" -- "$cur"))
            return ;;
        -p|--profile)
            COMPREPLY=($(compgen -W "1 2 3 4 5" -- "$cur"))
            return ;;
    esac

    # the command is the first word that is not an option or an option's value
    local cmd= cmd_index=0 i
    for ((i = 1; i < COMP_CWORD; i++)); do
        case ${COMP_WORDS[i]} in
            -d|--device|-p|--profile) ((i++)) ;;
            -*) ;;
            *) cmd=${COMP_WORDS[i]}; cmd_index=$i; break ;;
        esac
    done

    if [[ -z $cmd ]]; then
        if [[ $cur == -* ]]; then
            COMPREPLY=($(compgen -W "--device --profile --help --version" -- "$cur"))
        else
            COMPREPLY=($(compgen -W "$commands" -- "$cur"))
        fi
        return
    fi

    # arguments of the command typed so far, without -p/-d and their values
    local -a args=()
    for ((i = cmd_index + 1; i < COMP_CWORD; i++)); do
        case ${COMP_WORDS[i]} in
            -d|--device|-p|--profile) ((i++)) ;;
            *) args+=("${COMP_WORDS[i]}") ;;
        esac
    done

    case $cmd in
        profile)
            COMPREPLY=($(compgen -W "1 2 3 4 5" -- "$cur")) ;;
        set)
            # KEY=VALUE; "=" is a word break in bash unless the user removed it
            local key= val= prefix=
            if [[ $cur == "=" ]]; then
                key=$prev
            elif [[ $cur == *=* ]]; then
                key=${cur%%=*} val=${cur#*=} prefix="$key="
            elif [[ $prev == "=" ]]; then
                key=${COMP_WORDS[COMP_CWORD-2]} val=$cur
            fi
            if [[ -z $key ]]; then
                compopt -o nospace 2>/dev/null
                COMPREPLY=($(compgen -W "dpi1= dpi2= dpi3= dpi4= dpi5= dpi-active= dpi-enabled= polling= angle-snapping= debounce= effect= render= theme= speed= brightness= led= led-enable= --profile" -- "$cur"))
                return
            fi
            local values=
            case $key in
                dpi[1-5]) values="400 800 1200 1600 3200 6400 16000" ;;
                dpi-active) values="1 2 3 4 5" ;;
                dpi-enabled) values="1,2,3,4,5" ;;
                polling) values="125 250 500 1000" ;;
                angle-snapping) values="on off" ;;
                debounce) values="8" ;;
                effect) values=$effects ;;
                render) values="engine mouse" ;;
                theme) values="1 2 3 4 5 6 7 8 9 10" ;;
                speed) values="1 2 3 4 5 6 7 8 9 10 11" ;;
                brightness) values="0 64 128 192 255" ;;
                led) values="all: wheel: left: right:"; compopt -o nospace 2>/dev/null ;;
                led-enable) values="all none" ;;
            esac
            COMPREPLY=($(compgen -P "$prefix" -W "$values" -- "$val")) ;;
        bind)
            case ${#args[@]} in
                0) COMPREPLY=($(compgen -W "$buttons --profile" -- "$cur")) ;;
                1) COMPREPLY=($(compgen -W "$types" -- "$cur")) ;;
            esac ;;
        macro)
            case $prev in
                -b|--button) COMPREPLY=($(compgen -W "$buttons" -- "$cur")) ;;
                --text|--delay|--name) ;;
                *) COMPREPLY=($(compgen -W "--button --text --delay --name --profile" -- "$cur")) ;;
            esac ;;
        direct)
            COMPREPLY=($(compgen -W "off" -- "$cur")) ;;
        shift-light)
            COMPREPLY=($(compgen -W "on off solid pulse --profile" -- "$cur")) ;;
        engine)
            if [[ $prev == --mode ]]; then
                COMPREPLY=($(compgen -W "auto aimo heartbeat" -- "$cur"))
            else
                COMPREPLY=($(compgen -W "--mode" -- "$cur"))
            fi ;;
        backup|restore)
            compopt -o default 2>/dev/null
            COMPREPLY=($(compgen -f -- "$cur")) ;;
        show|buttons|reset-buttons|dump)
            COMPREPLY=($(compgen -W "--profile" -- "$cur")) ;;
    esac
}

complete -F _rossat_cli rossat-cli
