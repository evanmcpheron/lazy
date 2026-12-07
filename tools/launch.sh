#!/bin/sh
# Run from any directory. The caller's working directory remains the project.
set -eu
config_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
profile_dir=${NVIM_WORK_PROFILE:-"${XDG_STATE_HOME:-$HOME/.local/state}/nvim-work-profile"}
export XDG_CONFIG_HOME="$(dirname -- "$config_dir")" NVIM_APPNAME="$(basename -- "$config_dir")"
export XDG_STATE_HOME="$profile_dir/state" XDG_DATA_HOME="$profile_dir/data" XDG_CACHE_HOME="$profile_dir/cache"
export XDG_CONFIG_DIRS="$profile_dir/system-config" XDG_DATA_DIRS="$profile_dir/system-data"
unset VIMINIT EXINIT MYVIMRC VIM VIMRUNTIME LUA_PATH LUA_CPATH NODE_PATH NODE_OPTIONS NVIM_LOG_FILE
exec nvim "$@"
