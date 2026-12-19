-- Links: Hammerspoon is the default browser and opens every http(s) link in one browser, in one
-- profile (what Finicky did). Set in ~/.config/hammerspoon/local.lua (this Mac only):
--   browser = { app = "Google Chrome", profile = "Profile 1" },
-- app: name as in /Applications without .app. profile: optional, Chromium browsers only (Chrome,
-- Brave, Edge); it's the folder name chrome://version shows as "Profile Path" ("Default", "Profile 1").
-- With no browser set this does nothing. To stop: remove it, then pick a browser in System Settings
-- → Desktop & Dock → Default web browser.

local M = {}

local LOCAL = os.getenv("HOME") .. "/.config/hammerspoon/local.lua"
local ME = hs.processInfo.bundleID -- org.hammerspoon.Hammerspoon

local function configBrowser()
  if not hs.fs.attributes(LOCAL) then return nil end
  local ok, cfg = pcall(dofile, LOCAL)
  if not ok then
    print("links: " .. tostring(cfg))
    return nil
  end
  return type(cfg) == "table" and type(cfg.browser) == "table" and cfg.browser.app and cfg.browser or nil
end

function M.open(url)
  local b = M.browser
  local args
  if b.profile and b.profile ~= "" then
    -- -n: a running Chrome ignores --args otherwise; the new one hands the link to it and quits
    args = { "-na", b.app, "--args", "--profile-directory=" .. b.profile, url }
  else
    args = { "-a", b.app, url }
  end
  hs.task.new("/usr/bin/open", nil, args):start()
end

function M.start()
  M.browser = configBrowser()
  if not M.browser then return end
  hs.urlevent.httpCallback = function(_, _, _, url) M.open(url) end
  -- Only when it isn't already: macOS asks you to confirm each change
  if hs.urlevent.getDefaultHandler("http") ~= ME then hs.urlevent.setDefaultHandler("http") end -- https too
end

return M
