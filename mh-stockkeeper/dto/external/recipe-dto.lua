---@class ExternalRecipeDto
---@field left_ingredient_id integer
---@field right_ingredient_id integer
---@field result_id integer
---@field reference table
local ExternalRecipeDto = {}

---@param left_ingredient_id integer
---@param right_ingredient_id integer
---@param result_id integer
---@param reference table
---@return ExternalRecipeDto
function ExternalRecipeDto:new(
    left_ingredient_id,
    right_ingredient_id,
    result_id,
    reference
)
    self.__index = self
    return setmetatable({
        left_ingredient_id = left_ingredient_id,
        right_ingredient_id = right_ingredient_id,
        result_id = result_id,
        reference = reference
    }, self)
end

return ExternalRecipeDto
