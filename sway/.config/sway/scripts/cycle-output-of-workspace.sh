#!/bin/bash
# Move the current workspace to the next output

next_output=$(swaymsg -t get_outputs | jq -r '
    map(select(.active))
    | (map(.focused) | index(true)) as $i
    | .[($i + 1) % length].name')

swaymsg "move workspace to output \"$next_output\""
