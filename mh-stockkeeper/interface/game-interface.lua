---@class GameInterface
local GameInterface = {}

---@param o table
---@return GameInterface
function GameInterface:new(o)
    self.__index = self
    return setmetatable(o or {}, self)
end

---@return table<integer, ItemDto>
function GameInterface:get_items()
    return {} -- abstract
end

---@return table<integer, ItemDto>
function GameInterface:get_craftable_items()
    return {} -- abstract
end

---@return table<integer, boolean>
function GameInterface:get_ingredients()
    return {} -- abstract
end

---@return table<integer, BoxItemDto>
function GameInterface:get_box_items()
    return {} -- abstract
end

---@param pre_function function?
---@param post_function function?
function GameInterface:hook_item_update(pre_function, post_function)
    return -- abstract
end

---@param pre_function function?
---@param post_function function?
function GameInterface:hook_game_update(pre_function, post_function)
    return -- abstract
end

---@param recipe RecipeDto
---@param quantity integer
function GameInterface:craft(recipe, quantity)
    return 0 -- abstract
end

---@param message string
function GameInterface:notify(message)
    return "" -- abstract
end

return GameInterface
