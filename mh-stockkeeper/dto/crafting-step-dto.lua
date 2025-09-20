---@class CraftingStepDto
---@field recipe RecipeDto
---@field quantity integer
local CraftingStepDto = {}

---@param recipe RecipeDto
---@param quantity integer
---@return CraftingStepDto
function CraftingStepDto:new(recipe, quantity)
    self.__index = self
    return setmetatable({
        recipe = recipe,
        quantity = quantity
    }, self)
end

---@return integer
function CraftingStepDto:get_result_id()
    return self.recipe:get_result_id()
end

return CraftingStepDto
