local Script = require("mh-stockkeeper.script")
local WildsInterface = require("mh-stockkeeper.interface.wilds.wilds-interface")

local script = Script:from_game_interface(WildsInterface:from_sdk())
script:setup_hooks()
script:setup_imgui()
