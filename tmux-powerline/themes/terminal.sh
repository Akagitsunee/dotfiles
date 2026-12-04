# shellcheck shell=bash disable=SC2034
# Colors from the terminal's own 16-colour palette, so the bar follows whatever Ghostty theme is set
# (Catppuccin, Kanagawa, Claude Dark, ...). Layout lives in _bubble_layout.sh.
thm_bg="colour0"   # palette black: tab and segment background
thm_fg="colour7"   # palette white: text, and the active tab's bubble
blue="colour4"
thm_cyan="colour6"
thm_black="colour0"
thm_gray="colour8" # palette bright black: git branch + path bubble
color1="colour0"   # session info bubble
thm_outside="default" # around the tab bubbles: the terminal background, no box
spotify_black="#191414"

# shellcheck source=_bubble_layout.sh
source "${TMUX_POWERLINE_DIR_USER_THEMES}/_bubble_layout.sh"
