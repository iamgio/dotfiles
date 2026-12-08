-- Turns shift+up/down into a few lines of wheel scrolling while Rex is
-- frontmost, since Rex's scrolling is built in and cannot be rebound from its
-- config. Like a wheel, it scrolls the pane under the mouse pointer.
local M = {}

local REX_BUNDLE_ID = "com.superlogical.rex"
local LINES_PER_PRESS = 2

local directions = {
  [hs.keycodes.map.up] = 1,
  [hs.keycodes.map.down] = -1,
}

local function isRexFrontmost()
  local app = hs.application.frontmostApplication()
  return app ~= nil and app:bundleID() == REX_BUNDLE_ID
end

local function onlyShift(flags)
  -- Arrow keys always carry the fn flag on macOS, so fn is not checked.
  return flags.shift and not (flags.cmd or flags.alt or flags.ctrl)
end

M.tap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(event)
  local direction = directions[event:getKeyCode()]
  if not direction or not onlyShift(event:getFlags()) or not isRexFrontmost() then
    return false
  end
  return true, {
    hs.eventtap.event.newScrollEvent({ 0, direction * LINES_PER_PRESS }, {}, "line"),
  }
end)

M.tap:start()

return M
