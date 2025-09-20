---@class CraftingPlanDto
---@field steps CraftingStepDto[]
---@field deficits ItemDto[]
local CraftingPlanDto = {}

---@param steps CraftingStepDto[]
---@param deficits ItemDto[]
---@return CraftingPlanDto
function CraftingPlanDto:new(steps, deficits)
    self.__index = self
    return setmetatable({
        steps = steps,
        deficits = deficits
    }, self)
end

return CraftingPlanDto
