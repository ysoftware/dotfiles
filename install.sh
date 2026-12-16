#!/bin/sh
DIR=$(cd "$(dirname "$0")" && pwd)
UP_TO_DATE_MSG="Up to date: "

load() {
    local config_out="$1" statement="$2" comment="$3"
    if ! grep -Fsq "$statement" "$config_out"; then
        mkdir -p "$(dirname "$config_out")"
        echo "$statement $comment from: $DIR/install.sh" >> "$config_out"
        echo "'$statement' -> $config_out"
    else
        echo "${UP_TO_DATE_MSG}${config_out}"
    fi
}

link() {
    local link_in="$1" link_out="$2"
    if [ "$(readlink "$link_out")" = "$link_in" ]; then
        echo "${UP_TO_DATE_MSG}${link_out}"
    elif [ -e "$link_out" ] && [ ! -L "$link_out" ]; then
        echo "Skipped, not a symlink: $link_out"
    else
        mkdir -p "$(dirname "$link_out")"
        ln -sfn "$link_in" "$link_out" && echo "$link_in -> $link_out"
    fi
}

PRECOMMIT_IN="$DIR/git-precommit-no-checkin.sh"
chmod +x "$PRECOMMIT_IN"
git config --global core.hooksPath "$HOME/.githooks"

GHOSTTY_PLATFORM=linux
if [ "$(uname -s)" = Darwin ]; then
    GHOSTTY_PLATFORM=macos
fi

load "$HOME/.bash_profile" "source $DIR/bashrc" "#"
load "$HOME/.bashrc" "source $DIR/bashrc" "#"
load "$HOME/.tmux.conf" "source-file $DIR/tmux.conf" "#"
load "$HOME/.config/nvim/init.lua" "dofile(\"$DIR/nvim.lua\")" "--"

link "$DIR/yaroscheme.vim" "$HOME/.config/nvim/colors/yaroscheme.vim"
link "$DIR/ghostty/config.ghostty" "$HOME/.config/ghostty/config.ghostty"
link "$DIR/ghostty/platform-$GHOSTTY_PLATFORM.ghostty" "$HOME/.config/ghostty/platform.ghostty"
link "$DIR/ghostty/themes" "$HOME/.config/ghostty/themes"
link "$DIR/gdbinit" "$HOME/.config/gdb/gdbinit"
link "$DIR/ptyxis.palette" "$HOME/.local/share/org.gnome.Ptyxis/palettes/yaroscheme.palette"
link "$PRECOMMIT_IN" "$HOME/.githooks/pre-commit"
