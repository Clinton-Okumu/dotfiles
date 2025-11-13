#!/bin/bash
# Start dunst only if it's not already running
if ! pgrep -x dunst >/dev/null; then
  dunst &
fi

