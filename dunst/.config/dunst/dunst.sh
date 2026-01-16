#!/bin/bash
if ! pgrep -x dunst >/dev/null; then
  dunst &
fi
