#!/bin/sh

get_upsd_user_password() {
    local username="$1"
    local password_line
    local password

    if [ -z "$username" ]; then
        echo "Usage: get_upsd_user_password <username>"
        return 1
    fi

    if [ ! -f "/etc/nut/upsd.users" ]; then
        echo "Error: File /etc/nut/upsd.users not found"
        return 1
    fi

    password_line=$(awk -v user="$username" '
        BEGIN { in_section = 0 }
        /^\[.*\]$/ {
            in_section = ($0 == "[" user "]")
        }
        in_section && /^[[:space:]]*password[[:space:]]*=/ {
            print $0
            exit
        }
    ' /etc/nut/upsd.users)

    if [ -n "$password_line" ]; then
        password=$(echo "$password_line" | sed -n 's/^[[:space:]]*password[[:space:]]*=[[:space:]]*//p')
        echo "$password"
    else
        echo "Error: User '$username' not found or password not set"
        return 1
    fi
}

password=$(get_upsd_user_password "admin")

beeper_status=$(upsc ippon@localhost ups.beeper.status 2>&1 | grep -v '^Init SSL')

if [ "$beeper_status" = "enabled" ] ; then
	upscmd -u admin -p "$password" ippon beeper.toggle
fi

