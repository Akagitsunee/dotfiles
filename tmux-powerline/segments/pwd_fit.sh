# shellcheck shell=bash
# Like the built-in pwd segment, but sized to fit. With absolute-centre each side gets
# (width - tabs)/2 columns, so this measures the tab list and trims the path to stay inside the left half.

# shellcheck source=/dev/null
source "${TMUX_POWERLINE_DIR_LIB}/tmux_adapter.sh"

PWD_FIT_MAX="${TMUX_POWERLINE_SEG_PWD_MAX_LEN:-40}"
PWD_FIT_LEFT=30 # session + branch bubbles (branch is capped at 20 in config.sh)
PWD_FIT_TAB_NAME=12 # must match the name cut in themes/_bubble_layout.sh

generate_segmentrc() {
	echo "export TMUX_POWERLINE_SEG_PWD_MAX_LEN=\"${PWD_FIT_MAX}\""
}

# Width of the whole window list, from the formats in themes/_bubble_layout.sh.
tabs_width() {
	local total=0 active flags idx name len
	while IFS='|' read -r active idx flags name; do
		len=${#name}
		if [ "$active" = 1 ]; then
			total=$((total + ${#idx} + ${#flags} + len + 7)) # " 5* | zsh " plus the two round caps
		else
			((len > PWD_FIT_TAB_NAME)) && len=$((PWD_FIT_TAB_NAME + 1)) # cut name ends in an ellipsis
			total=$((total + ${#idx} + (${#flags} > 0 ? ${#flags} : 1) + len + 5))
		fi
	done < <(tmux list-windows -F '#{window_active}|#I|#{window_flags}|#{window_name}')
	echo "$total"
}

run_segment() {
	# tmux runs segments without a UTF-8 locale; without it ${#name} would count bytes.
	export LC_ALL=en_US.UTF-8
	local width budget tcwd dir ttcwd offset
	width=$(tmux display -p '#{client_width}')
	budget=$(((width - $(tabs_width)) / 2 - PWD_FIT_LEFT))

	# No room: print nothing so the whole segment (bubble included) is skipped.
	[ "$budget" -le 0 ] && return 0

	tcwd=$(tp_get_tmux_cwd)
	dir=${tcwd##*/}

	# Little room: just the folder name.
	if [ "$budget" -lt 12 ]; then
		echo "$dir"
		return 0
	fi

	# Otherwise trim from the left, never cutting the last folder.
	local max_len=$((budget > PWD_FIT_MAX ? PWD_FIT_MAX : budget))
	max_len=$((max_len < ${#dir} ? ${#dir} : max_len))
	ttcwd=${tcwd/#$HOME/\~}
	offset=$((${#ttcwd} - max_len))
	if [ "$offset" -gt 0 ]; then
		# Keep room for the "···/" prefix so the result never exceeds the budget.
		offset=$((offset + 4))
		ttcwd=${ttcwd:$offset}
		ttcwd="···/${ttcwd#*/}"
	fi
	echo "$ttcwd"
	return 0
}
