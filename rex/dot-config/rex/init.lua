-- Rex config, migrated from ~/.tmux.conf.
-- Ghostty and Alacritty configs bind no keys, so nothing comes from them.

-- tmux prefix ctrl+s: it starts every sequence below, so ctrl+s twice sends
-- a real ctrl+s to the program in the pane.
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })

-- Pane focus (tmux: bind -n M-<arrow> select-pane)
-- alt+left and alt+right are left unbound on purpose: Rex's default keeps
-- them as word jumps in the shell. Focus left/right is alt+cmd+left/right.
rex.bind("alt+up", "pane.focus", { direction = "up" })
rex.bind("alt+down", "pane.focus", { direction = "down" })

-- Tabs (tmux: bind -n S-Left/S-Right previous-window/next-window)
rex.bind("shift+left", "client.tab.previous")
rex.bind("shift+right", "client.tab.next")

-- Reload config (tmux: bind r source-file ~/.tmux.conf)
rex.bind("ctrl+s>r", "client.config.reload")

-- Splits (tmux: bind - split-window -v, bind '\' split-window -h)
rex.bind("ctrl+s>-", "pane.split", { direction = "down" })
rex.bind("ctrl+s>\\", "pane.split", { direction = "right" })
