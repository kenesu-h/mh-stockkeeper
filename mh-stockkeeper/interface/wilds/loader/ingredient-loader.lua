---@class IngredientLoader
local IngredientLoader = {}

---@param o table
---@return IngredientLoader
function IngredientLoader:new(o)
    o = o or {}
    setmetatable(o, self)
    self.__index = self
    return o
end

---@param items table<integer, ItemDto>
---@return table<integer, boolean>
function IngredientLoader:load(items)
    local ingredients --[[@type table<integer, boolean>]] = {}

    for _, item in pairs(items) do
        if #item.recipes == 0 then
            goto continue
        end

        local item_ingredients = item:get_ingredients()
        for ingredient_id, _ in pairs(item_ingredients) do
            ingredients[ingredient_id] = true
        end

        ::continue::
    end

    return ingredients
end

return IngredientLoader
