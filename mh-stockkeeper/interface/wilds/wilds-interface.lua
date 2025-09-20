local Class = require("mh-stockkeeper.class")
local TimeHistory = require("mh-stockkeeper.interface.mhws.time-history")
local GameInterface = require("mh-stockkeeper.interface.game-interface")
local ChatManager = require("mh-stockkeeper.interface.mhws.manager.chat-manager")
local ItemUtil = require("mh-stockkeeper.interface.mhws.util.item-util")
local ItemRecipeUtil = require("mh-stockkeeper.interface.mhws.util.item-recipe-util")
local ItemLoader = require("mh-stockkeeper.interface.mhws.loader.item-loader")
local BoxItemLoader = require("mh-stockkeeper.interface.mhws.loader.box-item-loader")
local IngredientLoader = require("mh-stockkeeper.interface.mhws.loader.ingredient-loader")

---@class WildsInterface: GameInterface
---@field __items table<integer, ItemDto>
---@field __craftable_items table<integer, ItemDto>
---@field __ingredients table<integer, boolean>
---@field __time_history TimeHistory
---@field __box_item_loader BoxItemLoader
---@field __item_util ItemUtil
---@field __item_recipe_util ItemRecipeUtil
---@field __chat_manager ChatManager
local WildsInterface = GameInterface:new {}

---@param items table<integer, ItemDto>
---@param craftable_items table<integer, ItemDto>
---@param ingredients table<integer, boolean>
---@param time_history TimeHistory
---@param box_item_loader BoxItemLoader
---@param item_util ItemUtil
---@param item_recipe_util ItemRecipeUtil
---@param chat_manager ChatManager
---@return WildsInterface
function WildsInterface:new(
    items,
    craftable_items,
    ingredients,
    time_history,
    box_item_loader,
    item_util,
    item_recipe_util,
    chat_manager
)
    self.__index = self
    local o = Class.super(self):new {
        items = items,
        craftable_items = craftable_items,
        ingredients = ingredients,
        time_history = time_history,
        item_util = item_util,
        item_recipe_util = item_recipe_util,
        box_item_loader = box_item_loader,
        chat_manager = chat_manager
    }
    return setmetatable(o, self)
end

---@return WildsInterface
function WildsInterface:from_sdk()
    local item_loader = ItemLoader:from_sdk()
    local items = item_loader:load()

    local craftable_items --[[@type table<integer, ItemDto>]] = {}
    for _, item in pairs(items) do
        if #item.recipes > 0 then
            craftable_items[item.id] = item
        end
    end

    local ingredient_loader = IngredientLoader:new({})

    return WildsInterface:new(
        items,
        craftable_items,
        ingredient_loader:load(items),
        TimeHistory:from_reframework(),
        BoxItemLoader:from_reframework(),
        ItemUtil:from_reframework(),
        ItemRecipeUtil:from_reframework(),
        ChatManager:from_reframework()
    )
end

---@return table<integer, ItemDto>
function WildsInterface:get_items()
    return self.__items
end

---@return table<integer, ItemDto>
function WildsInterface:get_craftable_items()
    return self.__craftable_items
end

---@return table<integer, boolean>
function WildsInterface:get_ingredients()
    return self.__ingredients
end

---@return table<integer, BoxItemDto>
function WildsInterface:get_box_items()
    return self.__box_item_loader:load(self.__items)
end

---@param pre_function function?
---@param post_function function?
function WildsInterface:hook_item_update(pre_function, post_function)
    self.__item_util:hook_change_item_num(pre_function, post_function)
end

---@param pre_function function?
---@param post_function function?
function WildsInterface:hook_game_update(pre_function, post_function)
    self.__time_history:hook_update(pre_function, post_function)
end

---@param recipe RecipeDto
---@param quantity integer
function WildsInterface:craft(recipe, quantity)
    self.__item_recipe_util:craft(recipe, quantity)
end

---@param message string
function WildsInterface:notify(message)
    self.__chat_manager:send_system_log(message)
end

return WildsInterface
