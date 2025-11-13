#!/usr/bin/env python3

import requests
import time
import os
import sys
from datetime import datetime
import shutil
import json

# The guilds (servers) IDS whose tags you want to include in your rotation. feel free to add as many as you want.
GUILDS = [
    "example",
    "example2",
    "example3",
]

# TOKEN - PUT YOUR TOKEN HERE. DON'T SHARE IT.
TOKEN = ""

# Number of seconds to wait between each tag change
COOLDOWN = 5


# Default variables, for first runs and edge cases
total_switches = 0
network_errors = 0
token_errors = 0
rate_errors = 0
other_errors = 0
recent_errors = []

# Name/location of your log/count file
LOG_FILE = "TagCarousel.log"

# ASCII Art - very important, don't remove it.
ASCII_ART = '''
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
'''

# Who doesn't have requests?
def check_requests():
    try:
        import requests
    except ImportError:
        print("Error: requests module is not installed. Please install it first.")
        print("Run: pip install requests")
        input("\nPress Enter to exit...")
        sys.exit(1)

def moron_check():
    if not TOKEN or TOKEN == "YOUR_TOKEN_HERE":
        print("Error: Please set your Discord token in the TOKEN variable")
        input("\nPress Enter to exit...")
        sys.exit(1)
    
    if len(GUILDS) == 0:
        print("Error: You haven't added any server/guild to the GUILDS array")
        input("\nPress Enter to exit...")
        sys.exit(1)
    
    for guild_id in GUILDS:
        if not guild_id.isdigit() or len(guild_id) != 19:
            print(f"'{guild_id}' is not a valid guild/server ID. Must be 19 digits.")
            input("\nPress Enter to exit...")
            sys.exit(1)

# Load counters from current log file (if present)
def load_log():
    global total_switches, network_errors, token_errors, rate_errors, other_errors, recent_errors
    
    if os.path.exists(LOG_FILE):
        try:
            with open(LOG_FILE, 'r', encoding='utf-8') as f:
                data = json.load(f)
                total_switches = int(data.get('total_switches', 0))
                network_errors = int(data.get('network_errors', 0))
                token_errors = int(data.get('token_errors', 0))
                rate_errors = int(data.get('rate_errors', 0))
                other_errors = int(data.get('other_errors', 0))
                recent_errors = data.get('recent_errors', [])
        except:
            pass

def get_terminal_size():
    try:
        size = shutil.get_terminal_size()
        return size.columns
    except:
        return 120

# Display the current status
def display():
    os.system('cls' if os.name == 'nt' else 'clear')
    term_width = get_terminal_size()
    
    color = '\033[38;2;242;166;179m'
    reset = '\033[0m'
    
    display_lines = []
    display_lines.append(f"{color}=== Discord Tag Carousel ==={reset}")
    display_lines.append("")
    display_lines.append(datetime.now().strftime('%d %B %Y, %H:%M:%S'))
    display_lines.append("")
    display_lines.append(f"Total tag switches: {color}{total_switches}{reset}")
    display_lines.append("")
    display_lines.append(f"Tags in rotation: {color}{len(GUILDS)}{reset}")
    display_lines.append("")
    display_lines.append(f"{color}Errors:{reset}")
    display_lines.append(f"  Network errors: {network_errors}")
    display_lines.append(f"  Token errors: {token_errors}")
    display_lines.append(f"  Rate errors: {rate_errors}")
    display_lines.append(f"  Other errors: {other_errors}")
    display_lines.append("")
    
    # Show recent errors only if they exist
    if len(recent_errors) > 0:
        display_lines.append("")
        display_lines.append(f"{color}Latest errors:{reset}")
        for err in recent_errors:
            display_lines.append(f"  {err}")
    
    # Check if terminal is wide enough for side-by-side layout
    if term_width >= 120:
        combine_with_ascii(display_lines)
    else:
        # Fall back to vertical layout on narrow terminals
        for line in display_lines:
            print(line)
        print("")
        print(ASCII_ART)

# Terminal render tinkering (thanks anthropic)
def combine_with_ascii(main_lines):
    ascii_lines = ASCII_ART.split('\n')
    
    # Process main lines and wrap long ones
    wrapped_lines = []
    for line in main_lines:
        # Strip ANSI codes to calculate actual display width
        clean_line = line
        for code in ['\033[38;2;242;166;179m', '\033[0m']:
            clean_line = clean_line.replace(code, '')
        
        if len(clean_line) <= 55:
            wrapped_lines.append(line)
        else:
            # Wrap long lines
            text = line
            first = True
            
            while text:
                if first:
                    wrapped_lines.append(text[:55])
                    text = text[55:]
                    first = False
                else:
                    if len(text) <= 51:
                        wrapped_lines.append("    " + text)
                        text = ""
                    else:
                        wrapped_lines.append("    " + text[:51])
                        text = text[51:]
    
    # Find max lines
    max_lines = max(len(wrapped_lines), len(ascii_lines))
    
    # Print lines side by side
    for i in range(max_lines):
        main_line = wrapped_lines[i] if i < len(wrapped_lines) else ""
        ascii_line = ascii_lines[i] if i < len(ascii_lines) else ""
        
        if ascii_line:
            # Strip ANSI codes to calculate actual display width for padding
            clean_line = main_line
            for code in ['\033[38;2;242;166;179m', '\033[0m']:
                clean_line = clean_line.replace(code, '')
            
            padding = 60 - len(clean_line)
            
            # Add padding manually
            if padding > 0:
                print(f"{main_line}{' ' * padding}{ascii_line}")
            else:
                print(f"{main_line} {ascii_line}")
        else:
            print(main_line)

# Send request
def send_request(guild_id):
    global total_switches
    
    payload = {
        "identity_guild_id": guild_id,
        "identity_enabled": True
    }
    
    headers = {
        "accept-encoding": "gzip, deflate, br, zstd",
        "accept-language": "en-GB",
        "authorization": TOKEN,
        "content-type": "application/json",
        "origin": "https://discord.com",
        "priority": "u=1, i",
        "referer": "https://discord.com/channels/@me/",
        "sec-ch-ua": '"Not:A-Brand";v="24", "Chromium";v="134"',
        "sec-ch-ua-mobile": "?0",
        "sec-ch-ua-platform": '"Windows"',
        "sec-fetch-dest": "empty",
        "sec-fetch-mode": "cors",
        "sec-fetch-site": "same-origin",
        "user-agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) discord/1.0.9191 Chrome/134.0.6998.179 Electron/35.1.5 Safari/537.36",
        "x-debug-options": "bugReporterEnabled",
        "x-discord-locale": "en-GB",
        "x-discord-timezone": "Europe/London"
    }
    
    try:
        response = requests.put(
            "https://discord.com/api/v9/users/@me/clan",
            headers=headers,
            json=payload,
            timeout=10
        )
        
        http_code = response.status_code
        body = response.text
        
        # Was the request accepted?
        if http_code == 200:
            total_switches += 1  # Tag switch was accepted by discord, increments the count.
        elif http_code == 401:
            count_error("token", body)
        elif http_code == 429:
            count_error("rate", body)
        else:
            count_error("other", f"HTTP {http_code}: {body}")
        
        return True
        
    except Exception as e:
        count_error("network", f"Request failed: {str(e)}")
        return False

# Categorize and count error
def count_error(error_type, message):
    global network_errors, token_errors, rate_errors, other_errors, recent_errors
    
    if error_type == "network":
        network_errors += 1
    elif error_type == "token":
        token_errors += 1
    elif error_type == "rate":
        rate_errors += 1
    elif error_type == "other":
        other_errors += 1
    
    # Add the error to the recent errors list (keep only last 3)
    error_msg = f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] ERROR ({error_type}): {message}"
    recent_errors.insert(0, error_msg)
    if len(recent_errors) > 3:
        recent_errors = recent_errors[:3]

# Save latest data (overwrite log file with current state)
def save_to_log(timestamp):
    try:
        data = {
            'timestamp': timestamp,
            'total_switches': total_switches,
            'network_errors': network_errors,
            'token_errors': token_errors,
            'rate_errors': rate_errors,
            'other_errors': other_errors,
            'recent_errors': recent_errors
        }
        
        with open(LOG_FILE, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2)
        
        return True
    except Exception as e:
        print(f"Error: Failed to write to {LOG_FILE}: {str(e)}", file=sys.stderr)
        return False

# Main function
def main():
    check_requests()
    moron_check()
    load_log()
    display()
    
    # Main loop
    try:
        while True:
            for guild_id in GUILDS:
                send_request(guild_id)
                display()
                save_to_log(datetime.now().strftime('%d %B %Y, %H:%M:%S'))
                time.sleep(COOLDOWN)
    except KeyboardInterrupt:
        print("\n\nStopping...")
        sys.exit(0)

# Run main function if script is executed directly
if __name__ == "__main__":
    main()