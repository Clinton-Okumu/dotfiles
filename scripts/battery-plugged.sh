#!/usr/bin/env bash

STATUS=$(cat /sys/class/power_supply/AC/online 2>/dev/null || cat /sys/class/power_supply/ACAD/online 2>/dev/null)

if [ "$STATUS" = "1" ]; then
    # When triggered by udev as root, target the active graphical user session
    if [ "$(id -u)" -eq 0 ]; then
        ACTIVE_USER=$(who | awk '$0 ~ /(:[0-9]|seat0|tty[0-9])/ {print $1; exit}')
        if [ -n "$ACTIVE_USER" ]; then
            USER_ID=$(id -u "$ACTIVE_USER")
            export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$USER_ID/bus"
            su - "$ACTIVE_USER" -c "DBUS_SESSION_BUS_ADDRESS=\"$DBUS_SESSION_BUS_ADDRESS\" notify-send -i battery-charging 'Charger Plugged In' 'Battery is now charging.'" 2>/dev/null
            exit 0
        fi
    fi
    notify-send -i battery-charging "Charger Plugged In" "Battery is now charging." 2>/dev/null
fi
