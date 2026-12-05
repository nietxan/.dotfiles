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

-- Project picker (tmux: bind f tmux-sessionizer). Lists the same folders the
-- sessionizer did, minus hidden ones and dependency folders, and opens the
-- chosen one in a new tab.
local projects_root = os.getenv("HOME") .. "/Projects"
local max_items = 2000 -- the most rex.ui.pick accepts

local function project_items()
  local r, err = rex.exec({
    "find", projects_root, "-mindepth", "1", "-maxdepth", "4",
    "(", "-name", ".*", "-o", "-name", "node_modules",
    "-o", "-name", "__pycache__", ")", "-prune",
    "-o", "-type", "d", "-print",
  }, { timeout = 15, stderr = false })
  if r == nil then error(err, 0) end

  local dirs = {}
  for dir in r.stdout:gmatch("[^\n]+") do
    local name = dir:sub(#projects_root + 2)
    local _, depth = name:gsub("/", "")
    dirs[#dirs + 1] = { path = dir, name = name, depth = depth }
  end
  -- Shallow folders first, so they survive if the list has to be cut.
  table.sort(dirs, function(a, b)
    if a.depth ~= b.depth then return a.depth < b.depth end
    return a.name < b.name
  end)

  local items = {}
  for i = 1, math.min(#dirs, max_items) do
    items[i] = { id = dirs[i].path, title = dirs[i].name, icon = "folder" }
  end
  return items
end

rex.action{
  name  = "open_project",
  title = "Open Project in New Tab…",
  args  = { dir = "string?" },
  run   = function(ctx, args)
    local dir = args.dir
    if dir == nil then
      local why
      dir, why = rex.ui.pick{
        title       = "Open project",
        placeholder = "Filter projects",
        items       = project_items(),
      }
      if dir == nil then
        if why == "cancelled" then return end
        error("open_project: " .. tostring(why), 0)
      end
    end

    local w, err = rex.session.new_window{
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = { cwd = dir },
      },
    }
    if err ~= nil then error(err, 0) end
    return { window_id = w.window_id }
  end,
}

-- New tab asks for a project. ctrl+s>c (tmux's new-window) opens a plain tab.
rex.bind("cmd+t", "open_project")
rex.bind("ctrl+s>f", "open_project")
rex.bind("ctrl+s>c", "client.tab.new")
