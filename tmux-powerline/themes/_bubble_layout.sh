# shellcheck shell=bash disable=SC2034,SC2128,SC1143
# Shared layout for the bubble and terminal themes. The themes only set the colors, then source this.
# Needs: thm_bg thm_fg thm_gray color1 spotify_black
# Optional: thm_outside, the colour around the tab bubbles (default: thm_bg). "default" = the
# terminal background, so the rounded ends sit on the bar with no box behind them.
thm_outside="${thm_outside:-$thm_bg}"

# --- Separators ---
TMUX_POWERLINE_SEPARATOR_LEFT_BOLD=""
TMUX_POWERLINE_SEPARATOR_LEFT_THIN=""
TMUX_POWERLINE_SEPARATOR_RIGHT_BOLD=""
TMUX_POWERLINE_SEPARATOR_RIGHT_THIN=""
TMUX_POWERLINE_SEPARATOR_THIN="|"

TMUX_POWERLINE_DEFAULT_LEFTSIDE_SEPARATOR=$TMUX_POWERLINE_SEPARATOR_RIGHT_BOLD
TMUX_POWERLINE_DEFAULT_RIGHTSIDE_SEPARATOR=$TMUX_POWERLINE_SEPARATOR_LEFT_BOLD

TMUX_POWERLINE_DEFAULT_BACKGROUND_COLOR=default
TMUX_POWERLINE_DEFAULT_FOREGROUND_COLOR=default

# --- Window list ---
# Active tab: full name. Inactive tabs: name cut to 12 chars so 7+ tabs still fit,
# and the index turns red on a bell (e.g. a Claude session waiting for input).
if [ -z "$TMUX_POWERLINE_WINDOW_STATUS_CURRENT" ]; then
	TMUX_POWERLINE_WINDOW_STATUS_CURRENT=(
		"#[bg=$thm_outside,fg=$thm_fg]"
		"$TMUX_POWERLINE_DEFAULT_RIGHTSIDE_SEPARATOR"
		"#[bg=$thm_fg,fg=$thm_bg]"
		" #I#F "
		"$TMUX_POWERLINE_SEPARATOR_THIN"
		" #W "
		"#[bg=$thm_outside,fg=$thm_fg]"
		"$TMUX_POWERLINE_DEFAULT_LEFTSIDE_SEPARATOR"
	)
fi

if [ -z "$TMUX_POWERLINE_WINDOW_STATUS_STYLE" ]; then
	TMUX_POWERLINE_WINDOW_STATUS_STYLE=(
		"bg=$thm_outside,fg=$thm_fg"
	)
fi

if [ -z "$TMUX_POWERLINE_WINDOW_STATUS_FORMAT" ]; then
	TMUX_POWERLINE_WINDOW_STATUS_FORMAT=(
		" #{?window_bell_flag,#[fg=red bold],}#I#{?window_flags,#F, }#[default] "
		"$TMUX_POWERLINE_SEPARATOR_THIN"
		" #{=/12/…:window_name} "
	)
fi

# --- Status segments ---
# Format: segment_name [bg] [fg] [separator] [sep_bg] [sep_fg] [spacing_disable] [separator_disable]
# Run `tmux-powerline/color-palette.sh` for 0-255 color numbers; the full option list is in the
# plugin's themes/default.sh. pwd_fit (segments/pwd_fit.sh) shrinks the path to the free width.
TMUX_POWERLINE_LEFT_STATUS_SEGMENTS=(
	"tmux_session_info $color1"
	"vcs_branch $thm_gray"
	"pwd_fit $thm_gray"
)

TMUX_POWERLINE_RIGHT_STATUS_SEGMENTS=(
	"now_playing $spotify_black"
	"battery $thm_bg $thm_fg"
	"date_day $thm_bg $thm_fg"
	"time $thm_bg $thm_fg"
)
