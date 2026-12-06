-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Omarchy's glassy toggles (default.hypr.glass) force blur size/passes and load
-- after hypr/looknfeel.lua, undoing Omablur's saved values on every reload.
-- Re-apply Omablur's marked block from looknfeel.lua once the toggles are in.
do
  local f = io.open(os.getenv("HOME") .. "/.config/hypr/looknfeel.lua", "r")
  if f then
    local src = f:read("*a")
    f:close()
    local block = src:match("%-%- BEGIN charlieras262%.omablur\n(.-)%-%- END charlieras262%.omablur")
    local chunk = block and load(block, "=omablur")
    if chunk then pcall(chunk) end
  end
end

-- Add any other personal Hyprland configuration below.

-- Open specific apps on specific workspaces.
o.window("steam", { workspace = "3" })
-- Override Omarchy's default float for the main Steam window (Friends List
-- and other popups are matched separately and stay floating).
o.window({ class = "steam", title = "Steam" }, { tile = true })
-- Steam games that open on workspace 6. Add the game's window class here --
-- open it once, run `hyprctl clients` while it's running, and copy the
-- "class:" value shown for its window. If a class contains regex special
-- characters (. + * ( ) etc.), escape them with a backslash, for example
-- "com\\.example\\.App".
local steam_game_classes = {
  "dota2",
}

for _, class in ipairs(steam_game_classes) do
  o.window(class, { workspace = "6" })
end

o.window("discord", { workspace = "5" })
o.window("zapfast", { workspace = "5" })
o.window({ title = "Windows VM - Omarchy" }, { workspace = "4" })
