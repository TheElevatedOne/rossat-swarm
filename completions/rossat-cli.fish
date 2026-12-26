# fish completion for rossat-cli

set -l commands list info profile show set buttons bind reset-buttons types macro direct dump shift-light calibrate tdcu engine backup restore

complete -c rossat-cli -f
complete -c rossat-cli -s d -l device -r -F -d 'hidraw path of the mouse'
complete -c rossat-cli -s p -l profile -x -a '1 2 3 4 5' -d 'Profile to work on'
complete -c rossat-cli -s h -l help -d 'Show help'
complete -c rossat-cli -l version -d 'Show the version'

complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a list -d 'List supported devices'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a info -d 'Device, firmware and active profile'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a profile -d 'Show or switch the active profile'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a show -d 'Show the settings of a profile'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a set -d 'Change settings (KEY=VALUE ...)'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a buttons -d 'Show the button assignment'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a bind -d 'Assign a function to a button'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a reset-buttons -d 'Restore the factory button layout'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a types -d 'List button function names'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a macro -d 'Show or store a text macro'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a direct -d 'Host-controlled LED colours'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a dump -d 'Hex dump of the raw reports'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a shift-light -d 'Lighting while Easy-Shift is held'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a calibrate -d 'Sensor calibration for your surface'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a tdcu -d 'Show the stored sensor calibration'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a engine -d 'Run the lighting engine'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a backup -d 'Save all profiles to a file'
complete -c rossat-cli -n "not __fish_seen_subcommand_from $commands" -a restore -d 'Write a backup to the mouse'

complete -c rossat-cli -n '__fish_seen_subcommand_from profile' -a '1 2 3 4 5'

# set KEY=VALUE
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'dpi1= dpi2= dpi3= dpi4= dpi5=' -d 'DPI or XxY, 100-16000 in steps of 50'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'dpi-active=1 dpi-active=2 dpi-active=3 dpi-active=4 dpi-active=5' -d 'Selected DPI level'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'dpi-enabled=1,2,3,4,5' -d 'Enabled DPI levels'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'polling=125 polling=250 polling=500 polling=1000' -d 'Polling rate in Hz'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'angle-snapping=on angle-snapping=off' -d 'Angle snapping'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'debounce=' -d 'Debounce time in ms (factory 8)'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'effect=off effect=fully-lit effect=blinking effect=breathing effect=heartbeat effect=color-cycle effect=snake effect=breathing-2 effect=heartbeat-2 effect=aimo effect=colorwave' -d 'Lighting effect'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'render=engine render=mouse' -d 'Who draws the effect'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'theme=1 theme=2 theme=3 theme=4 theme=5 theme=6 theme=7 theme=8 theme=9 theme=10' -d 'AIMO colour theme'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'speed=1 speed=2 speed=3 speed=4 speed=5 speed=6 speed=7 speed=8 speed=9 speed=10 speed=11' -d 'Effect speed'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'brightness=' -d 'Brightness 0-255'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'led=all: led=wheel: led=left: led=right:' -d 'LEDs:#RRGGBB[@ALPHA]'
complete -c rossat-cli -n '__fish_seen_subcommand_from set' -a 'led-enable=all led-enable=none' -d 'Enabled LEDs'

# bind BUTTON TYPE [ARGS]
function __rossat_cli_bind_args
    # number of words after "bind", options and their values not counted
    set -l words (commandline -opc)
    set -l n 0
    set -l seen 0
    set -l skip 0
    for w in $words[2..-1]
        if test $skip -eq 1
            set skip 0
            continue
        end
        switch $w
            case -p --profile -d --device
                set skip 1
            case bind
                if test $seen -eq 0
                    set seen 1
                else
                    set n (math $n + 1)
                end
            case '*'
                test $seen -eq 1; and set n (math $n + 1)
        end
    end
    echo $n
end

set -l buttons 1 2 3 4 5 6 7 8 9 10 11 12 shift+1 shift+2 shift+3 shift+4 shift+5 shift+6 shift+7 shift+8 shift+9 shift+10 shift+11 shift+12
complete -c rossat-cli -n '__fish_seen_subcommand_from bind; and test (__rossat_cli_bind_args) -eq 0' -a "$buttons" -d 'Button'
complete -c rossat-cli -n '__fish_seen_subcommand_from bind; and test (__rossat_cli_bind_args) -eq 1' -a 'unused click menu universal-scroll double-click shortcut disabled forward backward tilt-left tilt-right scroll-up scroll-down quicklaunch profile-cycle profile-up profile-down dpi-cycle dpi-up dpi-down windows-key open-driver open-player prev-track next-track play-pause stop mute volume-up volume-down macro timer timer-stop easyaim-1 easyaim-2 easyaim-3 easyaim-4 easyaim-5 easyshift easyshift-other easyshift-lock easyshift-all easyshift-lock-all brightness-up brightness-down' -d 'Function'

complete -c rossat-cli -n '__fish_seen_subcommand_from macro' -s b -l button -x -a "$buttons" -d 'Button'
complete -c rossat-cli -n '__fish_seen_subcommand_from macro' -l text -x -d 'Text to type'
complete -c rossat-cli -n '__fish_seen_subcommand_from macro' -l delay -x -d 'Delay after each key event in ms'
complete -c rossat-cli -n '__fish_seen_subcommand_from macro' -l name -x -d 'Macro name'

complete -c rossat-cli -n '__fish_seen_subcommand_from direct' -a off -d 'Give the LEDs back to the effect'
complete -c rossat-cli -n '__fish_seen_subcommand_from shift-light' -a 'on off solid pulse'
complete -c rossat-cli -n '__fish_seen_subcommand_from engine' -l mode -x -a 'auto aimo heartbeat' -d 'What to render'
complete -c rossat-cli -n '__fish_seen_subcommand_from backup restore' -F
