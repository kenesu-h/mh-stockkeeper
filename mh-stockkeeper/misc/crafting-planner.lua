local CraftingPlan = require("mh-stockkeeper.dto.crafting-plan-dto")
local CraftingStep = require("mh-stockkeeper.dto.crafting-step-dto")
local CraftingUtil = require("mh-stockkeeper.misc.crafting-util")

---@class CraftingPlanner
---@field __box_items table<integer, BoxItemDto>
---@field __rules table<integer, StockingRuleDto>
local CraftingPlanner = {}

---@param box_items table<integer, BoxItemDto>
---@param rules table<integer, StockingRuleDto>
---@return CraftingPlanner
function CraftingPlanner:new(box_items, rules)
    self.__index = self
    return setmetatable({
        __box_items = box_items,
        __rules = rules
    }, self)
end

---@param item ItemDto
---@param target_quantity integer
---@return CraftingPlanDto?
function CraftingPlanner:create_item_plan(item, target_quantity)
    if #item.recipes == 0 or target_quantity == 0 then
        return nil
    end

    -- While we could combine the results of multiple recipes,
    -- choosing the more optimal one is simpler for now
    local optimal_plan --[[@type CraftingPlanDto?]] = nil
    for _, recipe in ipairs(item.recipes) do
        local plan --[[@type CraftingPlanDto]] = self:create_recipe_plan(recipe, target_quantity)

        local optimal_steps --[=[@type CraftingStepDto[]]=] = {}
        if optimal_plan ~= nil then
            optimal_steps = optimal_plan.steps
        end
        local steps = plan.steps

        if (
                #optimal_steps == 0
                or steps[#steps].quantity > optimal_steps[#optimal_steps].quantity
            ) then
            optimal_plan = plan
        end
    end

    return optimal_plan
end

---@param recipe RecipeDto
---@param target_quantity integer
---@return CraftingPlanDto
function CraftingPlanner:create_recipe_plan(recipe, target_quantity)
    local steps --[=[@type CraftingStepDto[]]=] = {}
    local deficits --[=[@type ItemDto[]]=] = {}

    local left_effective_quantity = self:__get_effective_quantity(recipe.left_ingredient)
    local left_steps = self:__aggregate_ingredient_crafting_steps(
        recipe.left_ingredient,
        left_effective_quantity,
        target_quantity,
        steps,
        deficits
    )

    local left_quantity = self:__get_available_quantity(
        recipe.left_ingredient, left_effective_quantity, target_quantity, left_steps
    )
    if (
            not recipe.left_ingredient.is_infinite -- TODO: Field-of-field
            and left_quantity < target_quantity
        ) then
        table.insert(deficits, recipe.left_ingredient)
    end

    if recipe.right_ingredient == nil then
        table.insert(
            steps,
            CraftingStep:new(recipe, left_quantity)
        )

        return CraftingPlan:new(steps, deficits)
    end

    local right_effective_quantity = self:__get_effective_quantity(recipe.right_ingredient)
    local right_steps = self:__aggregate_ingredient_crafting_steps(
        recipe.right_ingredient,
        right_effective_quantity,
        target_quantity,
        steps,
        deficits
    )

    local right_quantity = self:__get_available_quantity(
        recipe.right_ingredient, right_effective_quantity, target_quantity, right_steps
    )
    if (
            not recipe.right_ingredient.is_infinite -- TODO: Field-of-field
            and right_quantity < target_quantity
        ) then
        table.insert(deficits, recipe.right_ingredient)
    end

    local craftable_quantity = self:__get_craftable_quantity(recipe, left_quantity, right_quantity)
    if craftable_quantity == 0 then
        return CraftingPlan:new(steps, deficits)
    end

    table.insert(
        steps,
        CraftingStep:new(recipe, craftable_quantity)
    )

    return CraftingPlan:new(steps, deficits)
end

---@param ingredient ItemDto
---@param current_quantity integer
---@param target_quantity integer
---@param steps CraftingStepDto[]
---@param deficits ItemDto[]
---@return table
function CraftingPlanner:__aggregate_ingredient_crafting_steps(
    ingredient,
    current_quantity,
    target_quantity,
    steps,
    deficits
)
    -- The fact that this is mutating _and_ returning data is far from ideal, but in turn it
    -- reduces much of the repetition. `generate_crafting_plan()` would be hellishly long otherwise
    local quantity_to_craft = CraftingUtil.get_quantity_to_craft(current_quantity, target_quantity)
    local plan = self:create_item_plan(ingredient, quantity_to_craft)
    if plan == nil then
        return {}
    end

    for _, step in ipairs(plan.steps) do
        table.insert(steps, step)
    end

    for _, deficit in ipairs(plan.deficits) do
        table.insert(deficits, deficit)
    end

    return plan.steps
end

---@param item ItemDto
---@param effective_quantity integer
---@param target_quantity integer
---@param steps CraftingStepDto[]
---@return integer
function CraftingPlanner:__get_available_quantity(
    item,
    effective_quantity,
    target_quantity,
    steps
)
    local available_quantity = effective_quantity

    -- If we already had enough of the item on hand, just use the quantity
    if available_quantity >= target_quantity then
        return target_quantity
    end

    -- If we needed to craft more of the item, factor in the crafted quantity
    local last_step = steps[#steps]
    if last_step ~= nil and last_step:get_result_id() == item.id then
        available_quantity = available_quantity + last_step.quantity
    end

    return available_quantity
end

---@param item ItemDto
---@return integer
function CraftingPlanner:__get_effective_quantity(item)
    local box_item = self.__box_items[item.id]
    local box_item_quantity = 0
    if box_item ~= nil then
        box_item_quantity = box_item.quantity
    end

    local target_quantity = 0
    if self.__rules[item.id] ~= nil then
        target_quantity = self.__rules[item.id].target_quantity
    end

    return math.max(0, box_item_quantity - target_quantity)
end

---@param recipe RecipeDto
---@param left_quantity integer
---@param right_quantity integer
---@return integer
function CraftingPlanner:__get_craftable_quantity(recipe, left_quantity, right_quantity)
    if recipe:is_left_ingredient_infinite() then
        return right_quantity
    end

    if recipe:is_right_ingredient_infinite() then
        return left_quantity
    end

    return math.min(left_quantity, right_quantity)
end

return CraftingPlanner
