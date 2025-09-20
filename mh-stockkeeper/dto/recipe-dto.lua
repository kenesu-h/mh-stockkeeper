local Constant = require("mh-stockkeeper.constant")

---@class RecipeDto
---@field left_ingredient ItemDto
---@field right_ingredient ItemDto?
---@field result ItemDto
---@field reference table
local RecipeDto = {}

---@param left_ingredient ItemDto
---@param right_ingredient ItemDto?
---@param result ItemDto
---@param reference table
---@return RecipeDto
function RecipeDto:new(
    left_ingredient,
    right_ingredient,
    result,
    reference
)
    self.__index = self
    return setmetatable({
        left_ingredient = left_ingredient,
        right_ingredient = right_ingredient,
        result = result,
        reference = reference
    }, self)
end

---@param items table<integer, ItemDto>
---@param external_recipe ExternalRecipeDto
---@return RecipeDto
function RecipeDto:from_external_recipe(items, external_recipe)
    local right_ingredient --[[@type ItemDto?]] = items[external_recipe.right_ingredient_id]
    if right_ingredient ~= nil and right_ingredient.id == Constant.NULL_ITEM_ID then
        right_ingredient = nil
    end

    return RecipeDto:new(
        items[external_recipe.left_ingredient_id],
        right_ingredient,
        items[external_recipe.result_id],
        external_recipe.reference
    )
end

---@return boolean
function RecipeDto:is_left_ingredient_infinite()
    return self.left_ingredient.is_infinite
end

---@return boolean
function RecipeDto:is_right_ingredient_infinite()
    return self.right_ingredient.is_infinite
end

---@return integer
function RecipeDto:get_result_id()
    return self.result.id
end

---@return string
function RecipeDto:get_result_name()
    return self.result.name
end

---@return table<integer, boolean>
function RecipeDto:get_ingredients()
    local ingredients --[[@type table<integer, boolean>]] = {}

    ingredients[self.left_ingredient.id] = true
    local left_ingredients = self.left_ingredient:get_ingredients()
    for ingredient_id, _ in pairs(left_ingredients) do
        ingredients[ingredient_id] = true
    end

    if self.right_ingredient ~= nil then
        ingredients[self.right_ingredient.id] = true
        local right_ingredients = self.right_ingredient:get_ingredients()
        for ingredient_id, _ in pairs(right_ingredients) do
            ingredients[ingredient_id] = true
        end
    end

    return ingredients
end

return RecipeDto
