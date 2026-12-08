-- Rex configuration, migrated from Ghostty (~/.config/ghostty/config).

-- tmux (~/.tmux.conf), prefix ctrl+b
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>ctrl+shift+-", "pane.send_key", { key = "ctrl+b" })
rex.bind("shift+left", "pane.focus", { direction = "left" })
rex.bind("shift+right", "pane.focus", { direction = "right" })
rex.bind("ctrl+b>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+b>-", "pane.split", { direction = "down" })
rex.bind("ctrl+b>r", "client.config.reload")

-- tmux (~/.tmux.conf:37) `bind g command-prompt -p "bottom cwd:" ...`:
-- ask for a directory, then split into a 2x2 grid whose bottom row starts
-- there and whose top row stays in the current directory. Focus stays put.
local SHELL = "com.superlogical.terminal.shell"

local function path_from_url(url)
  local path = url:gsub("^file://[^/]*", "")
  return (path:gsub("%%(%x%x)", function(hex) return string.char(tonumber(hex, 16)) end))
end

local function pane_cwd(block_id)
  local result = rex.block.call("com.superlogical.terminal", "pwd", { block_id = block_id })
  return result and result.pwd and path_from_url(result.pwd) or nil
end

local function expand_home(path)
  if path == "~" or path:sub(1, 2) == "~/" then
    return os.getenv("HOME") .. path:sub(2)
  end
  return path
end

local function split_after(anchor_id, direction, cwd)
  local split, err = rex.session.new_split{
    anchor_id = anchor_id,
    direction = direction,
    side = "after",
    focus = false,
    layout = rex.layout.block{ flavor = SHELL, options = { cwd = cwd } },
  }
  if not split then error(err, 0) end
  return split.block_ids[1]
end

rex.action{
  name = "grid_with_bottom_cwd",
  title = "Split into Grid with Bottom Directory…",
  run = function(ctx)
    local here = pane_cwd(ctx.block_id)
    local dir = rex.ui.input{ title = "bottom cwd:", value = here }
    if not dir then return end
    dir = expand_home(dir)
    local bottom_left = split_after(ctx.block_id, "vertical", dir)
    split_after(bottom_left, "horizontal", dir)
    split_after(ctx.block_id, "horizontal", here)
  end,
}

-- tmux's second prefix, C-_, which ctrl+/ types.
rex.bind("ctrl+/>g", "grid_with_bottom_cwd")
rex.bind("ctrl+/>ctrl+/", "pane.send_key", { key = "ctrl+/" })
