#!/bin/bash

# The guilds (servers) IDS whose tags you want to include in your rotation. feel free to add as many as you want.
GUILDS=(
    "example"
    "example2"
    "example3"
)

# TOKEN - PUT YOUR TOKEN HERE. DON'T SHARE IT.
TOKEN=""

# Number of seconds to wait between each tag change
COOLDOWN=5

# Default variables, for first runs and edge cases
total_switches=0
network_errors=0
token_errors=0
rate_errors=0
other_errors=0
recent_errors=()

# Name/location of your log/count file
LOG_FILE="TagCarousel.log"

# ASCII Art - very important, don't remove it.
ASCII_ART='
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣶⣿⣷⣶⣶⣦⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣰⣿⣿⣿⣿⣿⣿⣿⣷⣤⣤⣴⣶⣶⣶⣶⣶⣶⣶⣶⣶⣦⣤⣤⣀⡀⠀⠀⠀⠀⠀⠀⢀⣀⣀⣤⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⣾⣿⣿⣿⡿⢛⣿⣿⠿⠟⠋⠉⠁⡀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠉⠙⠛⠿⠿⣶⣦⣄⣀⣴⣿⣿⣿⣿⣿⣧⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⣠⣾⣿⣿⣿⣿⣿⣾⠿⠋⠁⠀⠀⠀⠠⠛⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠻⢿⣿⣿⣿⣿⣿⣿⣿⣷⡀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⢀⣴⣿⣿⣿⣿⣿⣿⠟⠁⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢦⡄⠀⠻⣿⣿⣿⣿⣿⣿⣿⣷⡄⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⣴⣿⣿⣿⣿⣿⣿⡟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢤⡀⠀⠀⠀⠀⠀⠀⠀⠙⢷⡀⠈⢿⣿⣿⣿⣿⣿⣿⣿⣄⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⢾⣿⣿⣿⣿⣿⣿⠏⠀⠀⠀⠀⡀⠀⠀⠀⢠⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠹⣆⠀⠀⠀⠀⠀⠀⠀⠈⠻⣦⣾⣿⣿⠿⢿⣿⣿⣿⣿⣆⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠻⣿⣿⣿⣿⠃⠀⠀⠀⠀⣠⠂⠀⠀⠀⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⣧⡀⠀⠀⠀⠀⠀⠀⠀⠹⣿⣿⣿⣧⠘⢿⣿⣿⣿⣿⣆⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠙⣿⣿⠇⠀⠀⠀⠀⢠⡟⠀⠀⢀⣴⣿⡇⠀⠀⠀⠀⠀⠀⣴⡄⠀⠀⠀⠀⠀⠘⣷⡀⠀⠀⠀⠀⠀⠀⠀⠹⣿⣿⣿⣇⠘⢿⣿⣿⣿⣿⣆⠀⠀⠀
⠀⠀⠀⠀⠀⠀⢰⣿⡟⠀⠀⠀⠀⠀⣼⠃⠀⢠⣾⠋⠸⣿⠀⡄⠀⠀⠀⠀⣿⣿⣄⠀⠀⢠⡀⠀⠸⣷⡀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⡄⢘⣿⣿⣿⣿⣿⠂⠀⠀
⠀⠀⠀⠀⠀⠀⣿⣿⣷⠄⠀⠀⠀⢰⣿⠀⣰⡿⠧⠤⣤⣿⡆⣷⠀⠀⠀⠀⣿⠉⢿⣦⠀⠘⣿⣦⡀⢻⣷⡀⠀⠀⠀⠀⠀⠀⢹⣿⣿⣿⣷⣿⣿⣿⣿⡿⠁⠀⠀⠀
⠀⠀⠀⠀⠀⢸⣿⣿⣿⠀⠀⠀⠀⢸⣿⣰⡿⠁⠀⠀⠀⠘⣿⣿⣇⠀⠀⠀⣿⠀⠠⣿⣷⣶⣿⡿⢿⣾⣿⣧⠀⠀⠀⠀⠀⠀⠸⣿⣿⣿⣿⣿⣿⣿⣿⡂⠀⠀⠀⠀
⠀⠀⠀⠀⠀⣾⡿⢿⣿⠀⠀⠀⠀⣸⣿⣿⣷⣿⣷⣦⣄⠀⣹⣿⣿⡄⠀⠀⣿⠀⠀⠀⠘⠿⣿⣧⠈⠻⣿⣿⡀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⠏⠘⣿⣇⡀⠀⠀⠀
⠀⠀⠀⠀⢀⣿⠇⢸⡿⢾⡄⠀⠀⣿⣿⠋⢱⣿⣿⣿⣿⣷⡟⢻⣿⣷⡀⠀⣿⡀⢠⣤⢀⣠⣬⣿⣤⣄⡘⢿⡇⠀⠀⠀⢸⡀⠀⢿⣿⣿⣿⣇⠀⠀⢿⣿⠀⠀⠀⠀
⠀⠀⠀⠀⢸⣿⠀⢸⡇⢸⡇⠀⠀⣿⣿⠀⣿⣿⣿⣿⣯⣉⣿⠀⠹⣿⣿⡄⢹⡇⢈⣴⣿⣿⣿⣿⣿⡿⣿⣿⣇⠀⠀⠀⢸⡇⠀⢸⣿⣿⣿⣿⠀⠀⢸⣿⡇⠀⠀⠀
⠀⠀⠀⠀⣿⡏⠀⣸⡇⣸⣿⡀⠀⣿⣷⠀⢻⣿⠛⠉⠻⣿⡇⠀⠀⠈⢿⣿⣼⣿⠘⣿⣿⣿⣿⣏⣹⡇⠘⣿⣿⠀⠀⠀⣾⡇⠀⢸⣇⣿⣿⣿⡀⠀⠈⣿⡇⠀⠀⠀
⠀⠀⠀⢀⣿⠇⠀⣿⣿⣿⣿⣇⠀⣿⡇⠀⠀⠙⠳⠶⠾⠋⠀⠀⠀⠀⠀⠙⠿⣿⣇⢻⣿⠛⠛⠻⣿⡇⠰⣿⡿⠀⠀⢠⣿⣿⣦⡀⣿⣿⣿⣿⠀⠀⠀⣿⣷⠀⠀⠀
⠀⠀⠀⣸⣿⠀⠀⣿⣿⣿⣿⣿⡄⢹⣿⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠋⠀⠻⠷⠴⠾⠋⠀⠀⣸⡇⠀⠀⣾⣿⣿⡿⢿⣿⣿⣿⣿⡇⠀⠀⠀⠀⢹⣿⠀
⠀⠀⠀⣿⡇⠀⠀⣿⣿⣿⡏⠹⣿⣾⣿⣿⣧⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣿⠃⢀⣾⣿⣿⣿⠁⠀⠀⣿⣿⣿⡇⠀⠀⠀⠀⢸⣿⠁
⠀⠀⢀⣿⠃⠀⢸⣿⣿⣿⡇⠀⠘⢿⣿⣿⣿⣿⡻⢶⣤⣀⡀⠀⠐⠶⠤⠴⠆⠀⠀⠀⠀⠀⠀⢀⣠⣴⣾⡏⣠⣿⣿⣿⡿⠃⠀⢻⣿⣿⡇⠀⠀⠀⠈⣿⡇⠀⠀⠀
⠀⠀⣸⣿⠀⢀⢸⣿⣿⣿⠀⠀⠀⠈⠻⠟⠻⣿⣿⣿⣿⣿⣿⣿⡷⢶⣶⣶⣦⣶⣶⣶⣶⣶⣿⠿⢟⣿⣿⣾⠟⠉⠉⠉⠀⠀⠀⢸⣿⣿⣿⠀⠀⠀⠀⣿⣇⠀⠀⠀
⠀⠀⣿⡇⠀⢸⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀⠈⠛⠿⢿⣿⣟⡹⣷⣴⡿⣿⣅⣰⣿⠋⠙⣿⣄⠀⠸⠿⠛⠁⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⠀⠀⠀⠀⢿⣿⠀⠀
⠀⢸⣿⠀⠀⣾⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⣿⣿⣿⠃⠈⢹⣷⣾⠋⠉⢷⡄⢶⣾⣿⣆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⠀⠀⠀⢸⣿⠀⠀
⠀⣾⡏⠀⠀⣿⣿⣿⣿⡏⠀⠀⠀⠀⠀⠀⠀⢀⣼⣿⣿⣿⣿⢠⠀⣼⢧⣿⠉⢉⠹⣿⣾⣿⣿⣿⣆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⠀⠀⠀⠸⣿⡄⠀
⢠⣿⠇⠀⠀⢻⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⣠⣿⣿⣿⣿⣿⣿⢸⢀⣿⠀⣿⠀⠀⠀⠈⢿⣿⣿⣿⣿⣧⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⠀⠀⠀⠀⣿⡇⠀
⢸⡿⠀⠀⠀⢸⣿⣿⣿⡇⠀⠀⠀⠀⣠⣾⣿⣿⣿⣿⣿⣫⡿⡆⢸⣿⡆⣿⠀⠀⠀⠀⣾⣿⣿⣿⣿⣿⣿⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⣿⣿⣿⠀⠀⠀⠀⣿⣷⠀
⢸⣧⠀⠀⠀⠈⣿⣿⣿⣧⠀⠀⠀⢠⣿⣿⣿⣿⣿⣿⣻⡟⡹⠁⣼⡟⠃⣿⡀⢸⡄⠀⠘⣿⣿⣿⣿⣿⣿⣿⣦⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⡇⠀⠀⠀⠀⢹⣿⡄
⢸⣏⠀⠀⠀⠀⢹⣿⣿⣿⠀⠀⠀⢸⣇⣈⣿⣿⣿⣿⣟⡘⠁⠀⣹⣷⣶⣟⠁⠀⢳⣀⣀⣘⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⠃⠀⠀⠀⠀⠘⣿⡇
⢸⣿⠀⠀⠀⠀⠈⣿⣿⣿⠀⠀⠀⠀⠛⠛⠛⢉⣼⣿⣿⣿⣧⣴⣿⣿⣿⣿⣆⢠⣶⣿⣿⣿⣿⣿⣿⣿⣿⡿⢿⣇⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⠀⠀⠠⠀⠀⠀⣿⣧
⠘⣏⠀⠀⠀⠀⠀⠸⣿⣿⡆⠀⠀⠀⠀⠀⠀⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣤⣾⡟⠀⠀⠀⠀⠀⠀⠀⣿⣿⠇⠀⠀⠐⠀⠀⠀⣿⣧
⠀⢻⣧⠀⠀⠀⠀⠀⢻⣿⣷⠀⠀⠀⠀⠀⠀⠀⠙⠿⣿⣿⣟⣻⣿⣿⣿⣿⣿⣿⣟⣻⣿⣿⣷⡿⠟⠁⠀⠉⠀⠀⠀⠀⠀⠀⠀⠀⢠⣿⡟⠀⠀⠀⢰⠀⠀⠀⣿⣿
⠀⠀⠹⣷⣀⠀⠀⠀⠀⢿⣿⡄⠀⠀⠀⠀⠀⠀⠀⠀⠈⢹⣯⣭⣿⣿⣿⣿⢻⣛⣉⣉⣁⣰⣿⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣼⡿⠁⠀⠀⢰⡎⠀⠀⣼⣿⡝
⠀⠀⠀⠘⢿⣿⣦⡀⠀⠘⢿⣿⣆⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣰⣿⠃⠀⢠⣶⠋⠀⢀⣼⣿⠋⠀
⠀⠀⠀⠀⠀⠙⠻⣿⣿⣶⣦⣽⣿⣦⠀⠀⠀⠀⠀⠀⠀⠈⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣴⡿⢃⣴⣿⠋⠀⢀⣴⣿⡿⠁⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠈⠙⠛⠛⠛⠿⠿⠃⠀⠀⠀⠀⠀⠀⠀⢹⣿⣿⣿⣿⣿⡿⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⣾⣿⣿⣿⣿⣀⣠⣶⣿⠟⠋⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⣿⣿⠀⣿⣿⣿⣿⣿⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠻⠿⠿⠿⠟⠛⠛⠛⠋⠁⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⠛⠿⠟⠛⠁⠀⢿⣿⣿⣿⡿⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
'

# Who doesn't have curl?
check_curl() {
    if ! command -v curl &> /dev/null; then
        echo "Error: curl is not installed. Please install it first."
        exit 1
    fi
}

moron_check() {
    if [[ -z "$TOKEN" || "$TOKEN" == "YOUR_TOKEN_HERE" ]]; then
        echo "Error: Please set your Discord token in the TOKEN variable"
        exit 1
    fi

    if [[ ${#GUILDS[@]} -eq 0 ]]; then
        echo "Error: You haven't added any server/guild to the GUILDS array"
        exit 1
    fi

    for guild_id in "${GUILDS[@]}"; do
        if ! [[ "$guild_id" =~ ^[0-9]{19}$ ]]; then
            echo "'$guild_id' is not a valid guild/server ID. Must be 19 digits."
            exit 1
        fi
    done
}

# Load counters from current log file (if present)
load_log() {
    if [[ -f "$LOG_FILE" ]]; then
        source "$LOG_FILE" 2>/dev/null || true
        [[ "$total_switches" =~ ^[0-9]+$ ]] || total_switches=0
        [[ "$network_errors" =~ ^[0-9]+$ ]] || network_errors=0
        [[ "$token_errors" =~ ^[0-9]+$ ]] || token_errors=0
        [[ "$rate_errors" =~ ^[0-9]+$ ]] || rate_errors=0
        [[ "$other_errors" =~ ^[0-9]+$ ]] || other_errors=0
        
        # if the array is not valid due to error shenanigans, reset it
        if [[ ! "$(declare -p recent_errors 2>/dev/null)" =~ "declare -a" ]]; then
            recent_errors=()
        fi
    fi
}

get_terminal_size() {
    if command -v tput &> /dev/null; then
        TERM_WIDTH=$(tput cols)
    else
        local size=($(stty size 2>/dev/null || echo 40 120))
        TERM_WIDTH=${size[1]}
    fi
}

# Display the current status
display() {
    clear
    get_terminal_size
    
    local color='\033[38;2;242;166;179m'
    local reset='\033[0m'
    
    local -a display_lines
    display_lines+=("$(printf "$color")=== Discord Tag Carousel ===$(printf "$reset")")
    display_lines+=("")
    display_lines+=("$(date '+%d %B %Y, %H:%M:%S')")
    display_lines+=("")
    display_lines+=("Total tag switches: $(printf "$color")$total_switches$(printf "$reset")")
    display_lines+=("")
    display_lines+=("Tags in rotation: $(printf "$color")${#GUILDS[@]}$(printf "$reset")")
    display_lines+=("")
    display_lines+=("$(printf "$color")Errors:$(printf "$reset")")
    display_lines+=("  Network errors: $network_errors")
    display_lines+=("  Token errors: $token_errors")
    display_lines+=("  Rate errors: $rate_errors")
    display_lines+=("  Other errors: $other_errors")
    display_lines+=("")
    
    # Show recent errors only if they exist
    if (( ${#recent_errors[@]} > 0 )); then
        display_lines+=("")
        display_lines+=("$(printf "$color")Latest errors:$(printf "$reset")")
        for err in "${recent_errors[@]}"; do
            display_lines+=("  $err")
        done
    fi
    
    # Check if terminal is wide enough for side-by-side layout
    if (( TERM_WIDTH >= 120 )); then
        combine_with_ascii "${display_lines[@]}"
    else
        # Fall back to vertical layout on narrow terminals
        printf '%s\n' "${display_lines[@]}"
        echo ""
        printf '%s\n' "$ASCII_ART"
    fi
}

# Terminal render tinkering (thanks anthropic)
combine_with_ascii() {
    local -a main_lines=("$@")
    local -a ascii_lines
    
    # Read ASCII art into array
    while IFS= read -r line; do
        ascii_lines+=("$line")
    done <<< "$ASCII_ART"
    
    # Process main lines and wrap long ones
    local -a wrapped_lines=()
    for line in "${main_lines[@]}"; do        
        if (( ${#line} <= 55 )); then
            wrapped_lines+=("$line")
        else
            # Wrap long lines
            local text="$line"
            local first=true
            
            while [[ -n "$text" ]]; do
                if $first; then
                    wrapped_lines+=("${text:0:55}")
                    text="${text:55}"
                    first=false
                else
                    if (( ${#text} <= 51 )); then
                        wrapped_lines+=("    $text")
                        text=""
                    else
                        wrapped_lines+=("    ${text:0:51}")
                        text="${text:51}"
                    fi
                fi
            done
        fi
    done
    
    # Find max lines
    local main_count=${#wrapped_lines[@]}
    local ascii_count=${#ascii_lines[@]}
    local max_lines=$((main_count > ascii_count ? main_count : ascii_count))
    
    # Print lines side by side
    for (( i = 0; i < max_lines; i++ )); do
        local main_line="${wrapped_lines[i]:-}"
        local ascii_line="${ascii_lines[i]:-}"
        
        if [[ -n "$ascii_line" ]]; then
            # Strip ANSI codes to calculate actual display width for padding
            local clean_line=$(echo "$main_line" | sed 's/\x1b\[[0-9;]*m//g')
            local padding=$((60 - ${#clean_line}))
            
            # Add padding manually
            if (( padding > 0 )); then
                printf "%s%*s%s\n" "$main_line" "$padding" "" "$ascii_line"
            else
                printf "%s %s\n" "$main_line" "$ascii_line"
            fi
        else
            printf "%s\n" "$main_line"
        fi
    done
}

# Send request
send_request() {
    local guild_id="$1"
    local payload="{\"identity_guild_id\":\"$guild_id\",\"identity_enabled\":true}"
    
    local response
    response=$(curl -s -w "\n%{http_code}" -X PUT "https://discord.com/api/v9/users/@me/clan" \
        -H "accept-encoding: gzip, deflate, br, zstd" \
        -H "accept-language: en-GB" \
        -H "authorization: $TOKEN" \
        -H "content-type: application/json" \
        -H "origin: https://discord.com" \
        -H "priority: u=1, i" \
        -H "referer: https://discord.com/channels/@me/" \
        -H "sec-ch-ua: \"Not:A-Brand\";v=\"24\", \"Chromium\";v=\"134\"" \
        -H "sec-ch-ua-mobile: ?0" \
        -H "sec-ch-ua-platform: \"Windows\"" \
        -H "sec-fetch-dest: empty" \
        -H "sec-fetch-mode: cors" \
        -H "sec-fetch-site: same-origin" \
        -H "user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) discord/1.0.9191 Chrome/134.0.6998.179 Electron/35.1.5 Safari/537.36" \
        -H "x-debug-options: bugReporterEnabled" \
        -H "x-discord-locale: en-GB" \
        -H "x-discord-timezone: Europe/London" \
        -d "$payload" 2>&1)
    
    local exit_code=$?
    
    if [[ $exit_code -ne 0 ]]; then
        count_error "network" "curl failed with exit code $exit_code"
        return 1
    fi
    
    # Parse response
    local body=$(echo "$response" | head -n -1)
    local http_code=$(echo "$response" | tail -n 1)
    
    # Was the request accepted?
    case "$http_code" in
        200)
            ((total_switches++)) # Tag switch was accepted by discord, increments the count.
            ;;
        401)
            count_error "token" "$body"
            ;;
        429)
            count_error "rate" "$body"
            ;;
        *)
            count_error "other" "HTTP $http_code: $body"
            ;;
    esac
    
    return 0
}

# Categorize and count error
count_error() {
    local error_type="$1"
    local message="$2"
    
    case "$error_type" in
        "network") ((network_errors++)) ;;
        "token") ((token_errors++)) ;;
        "rate") ((rate_errors++)) ;;
        "other") ((other_errors++)) ;;
    esac

    # Add the error to the recent errors list (keep only last 3)
    recent_errors=("[$(date '+%Y-%m-%d %H:%M:%S')] ERROR ($error_type): $message" "${recent_errors[@]}")
    if (( ${#recent_errors[@]} > 3 )); then
        recent_errors=("${recent_errors[@]:0:3}")
    fi
}

# Save latest data (overwrite log file with current state)
save_to_log() {
    local timestamp="$1"
    
    if ! {
        printf 'timestamp="%s"\n' "$timestamp"
        printf 'total_switches=%d\n' "$total_switches"
        printf 'network_errors=%d\n' "$network_errors"
        printf 'token_errors=%d\n' "$token_errors"
        printf 'rate_errors=%d\n' "$rate_errors"
        printf 'other_errors=%d\n' "$other_errors"
        printf 'recent_errors=('
        for err in "${recent_errors[@]}"; do
            printf ' %q' "$err"
        done
        printf ' )\n'
    } > "$LOG_FILE" 2>/dev/null; then
        echo "Error: Failed to write to $LOG_FILE" >&2
        return 1
    fi
}

# Main function
main() {
    check_curl
    moron_check
    load_log
    display

    exec 2>/dev/null # stupid thing to do but prevents edge case errors from spamming terminal

    # Main loop
    while true; do
        for guild_id in "${GUILDS[@]}"; do
            send_request "$guild_id"
            display
            save_to_log "$(date '+%d %B %Y, %H:%M:%S')"
            sleep "$COOLDOWN"
        done
    done
}

# Run main function if script is executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi