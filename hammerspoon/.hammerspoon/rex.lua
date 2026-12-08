local M = {}

local REX = "/opt/homebrew/bin/rex"

local function paneIds()
  local ids = {}
  for id in hs.execute(REX .. " block ls -q"):gmatch("%S+") do
    ids[#ids + 1] = id
  end
  return ids
end

function M.focusPane(n)
  hs.application.launchOrFocus("Rex")
  local id = paneIds()[n]
  if id then hs.execute(REX .. " focus " .. id) end
end

return M
