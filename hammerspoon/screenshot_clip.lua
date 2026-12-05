-- Screenshot to clipboard: macOS saves screenshots to ~/Documents/Screenshot (macos/setup.sh) but
-- can't also put them on the clipboard, so each new one there is copied to it. Paste with ⌘V.

local M = {}

local DIR = os.getenv("HOME") .. "/Documents/Screenshot"

function M.start()
  -- Made here too, in case Hammerspoon is set up before ./setup.sh macos_settings: a watcher on a
  -- missing folder never fires
  if not hs.fs.attributes(DIR) then hs.fs.mkdir(DIR) end
  M.watcher = hs.pathwatcher.new(DIR, function(paths)
    for _, p in ipairs(paths) do
      local name = p:match("[^/]+$")
      -- macOS writes a hidden ".Screenshot…" file first, then renames it; skip that and deletions
      if name:sub(1, 1) ~= "." and name:lower():match("%.png$") and hs.fs.attributes(p) then
        local img = hs.image.imageFromPath(p)
        if img then hs.pasteboard.writeObjects(img) end
      end
    end
  end):start()
end

return M
