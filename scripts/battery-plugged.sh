#!/bin/bash

STATUS=$(cat /sys/class/power_supply/AC/online)

if [ "$STATUS" -eq 1 ]; then
    notify-send "Charger Plugged In" "Battery is now charging."
fi