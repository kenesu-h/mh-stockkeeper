---@class ItemDto
---@field id integer
---@field name string
---@field is_infinite boolean
---@field recipes RecipeDto[]
local ItemDto = {}

---@param id integer
---@param name string
---@param is_infinite boolean
---@param recipes RecipeDto[]
---@return ItemDto
function ItemDto:new(
    id,
    name,
    is_infinite,
    recipes
)
    self.__index = self
    return setmetatable({
        id = id,
        name = name,
        is_infinite = is_infinite,
        recipes = recipes
    }, self)
end

---@param name string
---@param external_item ExternalItemDto
---@return ItemDto
function ItemDto:from_external_item(name, external_item)
    return ItemDto:new(
        external_item.id,
        name,
        external_item.is_infinite,
        {}
    )
end

---@return table<integer, boolean>
function ItemDto:get_ingredients()
    local ingredients --[[@type table<integer, boolean>]] = {}

    for _, recipe in ipairs(self.recipes) do
        local recipe_ingredients = recipe:get_ingredients()
        for ingredient_id, _ in pairs(recipe_ingredients) do
            ingredients[ingredient_id] = true
        end
    end

    return ingredients
end

return ItemDto
