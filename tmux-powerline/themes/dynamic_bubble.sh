# shellcheck shell=bash disable=SC2034
# Colors come from powerline_colors.sh, which nvim's theme sync generates while it runs. Layout lives in _bubble_layout.sh.
_PL_COLORS="${XDG_CONFIG_HOME:-$HOME/.config}/tmux/powerline_colors.sh"
if [ -f "$_PL_COLORS" ]; then
	# shellcheck source=/dev/null
	source "$_PL_COLORS"
	thm_bg="$PL_BG"
	thm_fg="$PL_FG"
	blue="$PL_ACCENT"
	thm_cyan="$PL_CYAN"
	thm_black="$PL_DIM_BG"
	thm_gray="$PL_GREY"
	color1="$PL_DIM_BG"
else
	# Catppuccin Frappe fallback
	thm_bg="#303446"
	thm_fg="#c6d0f5"
	blue="#8caaee"
	thm_cyan="#99d1db"
	thm_black="#292c3c"
	thm_gray="#414559"
	color1="#24273c"
fi

spotify_black="#191414" # intentionally never overridden

# shellcheck source=_bubble_layout.sh
source "${TMUX_POWERLINE_DIR_USER_THEMES}/_bubble_layout.sh"
