#!/bin/sh
# Focus the kitty tab for a git worktree, or open one at its path.
# usage: wt-tab.sh <tab title> <worktree path>
# Called by `wt switch -x` from the f7>w mapping in kitty.conf.
# Tab titles are `repo(branch)`; --focus-existing=@title matches them exactly.
exec kitten @ launch --type=tab --tab-title "$1" --cwd "$2" --focus-existing=@title
