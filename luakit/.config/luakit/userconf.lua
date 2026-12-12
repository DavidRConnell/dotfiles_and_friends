local modes = require("modes")
local settings = require("settings")

require("adblock")
require("adblock_chrome")

luakit.cache_dir = "/tmp/luakit"

modes.remove_binds("normal", {"<Control-d>"})
modes.remap_binds("normal", {
	{"{", "gT"},
	{"}", "gt"},
})

modes.add_binds("completion", {
    { "<Control-n>", "Select next matching completion item.",
        function (w) w.menu:move_down() end },
    { "<Control-p>", "Select previous matching completion item.",
      function (w) w.menu:move_up() end },
})

local actions = { scroll = {
    up = {
        desc = "Scroll the current page up.",
        func = function (w, m) w:scroll{ yrel = -settings.get_setting("window.scroll_step")*(m.count or 1) } end,
    },
    down = {
        desc = "Scroll the current page down.",
        func = function (w, m) w:scroll{ yrel =  settings.get_setting("window.scroll_step")*(m.count or 1) } end,
    },
}}

modes.add_binds({"normal", "insert"}, {
    { "<Control-n>",  actions.scroll.down },
    { "<Control-p>",    actions.scroll.up },
})
modes.add_binds("command", {
    { "<Control-p>", "Open completion menu.", function (w) w:set_mode("completion") end },
})

modes.remap_binds("normal", {
	{"<Control-d>", "ZQ"},
})

local editor = require("editor")
editor.editor_cmd = "emacsclient -ca ''"

local select = require("select")
local follow = require("follow")
follow.pattern_maker = follow.pattern_styles.match_label
select.label_maker = function ()
    local chars = charset("aoeusnth")
    return trim(sort(reverse(chars)))
end

settings.window.default_search_engine = "duckduckgo"

local webview = require("webview")
webview.add_signal("init", function (view)
    view:add_signal("new-window-decision", function (v, uri, reason)
        local w = window.ancestor(v)
        w:new_window(uri)
        return true
    end)
end)