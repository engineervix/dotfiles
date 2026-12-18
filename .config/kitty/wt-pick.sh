#!/bin/sh
# Open worktrunk's picker; the picked (or Alt-c created) worktree gets a kitty tab.
# Run by the f7>w mapping in kitty.conf, inside an overlay. Extra arguments go to
# `wt switch`, which lets you test it without the picker: wt-pick.sh --create x --no-cd -y
#
# kitty started by a launcher (Hyprland, the macOS Dock) does not have the PATH of
# your shell rc files, so add the places wt can live: cargo (Linux), Homebrew
# (macOS on Apple Silicon, then Intel). wt-tab.sh and wt's hooks inherit this PATH.
PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
export PATH
exec wt switch "$@" -x "$HOME/.config/kitty/wt-tab.sh" -- '{{ repo }}({{ branch | default(worktree_name) | sanitize }})' '{{ worktree_path }}'
