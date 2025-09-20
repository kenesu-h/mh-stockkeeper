local Constant = require("mh-stockkeeper.constant")
local Config = require("mh-stockkeeper.dto.config-dto")
local StockType = require("mh-stockkeeper.enum.stock-type")
local ConfigInterface = require("mh-stockkeeper.interface.config-interface")
local CraftingPlanner = require("mh-stockkeeper.misc.crafting-planner")
local CraftingUtil = require("mh-stockkeeper.misc.crafting-util")

---@class Script
local Script = {
    __game_interface --[[@type GameInterface]] = nil,
    __config_interface --[[@type ConfigInterface]] = nil,
    __will_restock --[[@type boolean]] = false
}

---@param o table
---@return Script
function Script:new(o)
    o = o or {}
    setmetatable(o, self)
    self.__index = self
    return o
end

---@param game_interface GameInterface
---@return Script
function Script:from_game_interface(game_interface)
    return Script:new({
        __game_interface = game_interface,
        __config_interface = ConfigInterface:new(
            Config:new({})
        ),
        __will_restock = false
    })
end

function Script:setup_hooks()
    self.__game_interface:hook_item_update(
        function(args)
            self:__on_item_update(args)
        end,
        nil
    )

    self.__game_interface:hook_game_update(
        nil,
        function(retval)
            self:__on_game_update(retval)
        end
    )
end

---@param args table<integer, void*>
function Script:__on_item_update(args)
    local item_id = sdk.to_int64(args[2]) & 0xFFFFFFFF
    local stock_type = sdk.to_int64(args[4]) & 0xFFFFFFFF

    if self:__should_restock(item_id, stock_type) then
        self.__will_restock = true
    end
end

---@param item_id integer
---@param stock_type StockType
---@return boolean
function Script:__should_restock(item_id, stock_type)
    local ingredients = self.__game_interface:get_ingredients()
    return ingredients[item_id] ~= nil and stock_type == StockType.BOX
end

---@param retval any
function Script:__on_game_update(retval)
    if self.__will_restock then
        self:restock_inventory()
        self.__will_restock = false
    end

    return retval
end

function Script:restock_inventory()
    local items = self.__game_interface:get_items()
    local rules = self.__config_interface:get_rules()
    local previous_rules --[[@type table<integer, StockingRuleDto>]] = {}

    for _, rule in ipairs(rules) do
        local box_items = self.__game_interface:get_box_items()
        if #box_items == 0 then
            return
        end

        local item = items[rule.item_id]
        local box_item = box_items[rule.item_id]

        local box_item_quantity = 0
        if box_item ~= nil then
            box_item_quantity = box_item.quantity
        end

        local planner = CraftingPlanner:new(box_items, previous_rules)
        local plan = planner:create_item_plan(
            item,
            CraftingUtil.get_quantity_to_craft(box_item_quantity, rule.target_quantity)
        )
        if plan == nil then
            goto continue
        end

        local crafted_quantities --[[@type table<integer, integer>]] = {}
        for _, step in ipairs(plan.steps) do
            self.__game_interface:craft(step.recipe, step.quantity)
            crafted_quantities[step:get_result_id()] = step.quantity

            print("Crafted " .. step.quantity .. " " .. step.recipe:get_result_name())
        end

        local message = self:__get_message(
            item,
            plan.steps,
            plan.deficits,
            box_item_quantity,
            crafted_quantities[rule.item_id] or 0,
            rule.target_quantity
        )
        self.__game_interface:notify(message)

        previous_rules[rule.item_id] = rule
        ::continue::
    end
end

---@param item ItemDto
---@param steps CraftingStepDto[]
---@param deficits ItemDto[]
---@param box_item_quantity integer
---@param crafted_quantity integer
---@param target_quantity integer
---@return string
function Script:__get_message(
    item,
    steps,
    deficits,
    box_item_quantity,
    crafted_quantity,
    target_quantity
)
    local message = ""
    if #deficits == 0 then
        return "Fully restocked " .. item.name .. " (" .. target_quantity .. ")"
    end

    local deficit_names --[=[@type string[]]=] = {}
    for _, deficit in ipairs(deficits) do
        table.insert(deficit_names, deficit.name)
    end

    local current_quantity = box_item_quantity + crafted_quantity
    if #steps > 0 then
        message = (
            "Partially restocked " .. item.name
            .. " (" .. current_quantity .. "/" .. target_quantity .. ")"
        )
    else
        message = (
            "Unable to restock " .. item.name
            .. " (" .. current_quantity .. "/" .. target_quantity .. ")"
        )
    end

    if #deficit_names then
        message = message .. "\nDeficits: " .. table.concat(deficit_names, ", ")
    end

    return message
end

function Script:setup_imgui()
    local craftable_items = self.__game_interface:get_craftable_items()
    self.__config_interface:load()

    local craftable_item_array --[=[@type ItemDto[]]=] = {}
    for _, item in pairs(craftable_items) do
        table.insert(craftable_item_array, item)
    end

    local item_ids_to_craftable_item_indices --[[@type table<integer, integer>]] = {}
    for i, item in ipairs(craftable_item_array) do
        item_ids_to_craftable_item_indices[item.id] = i
    end

    local item_names --[=[@type string[]]=] = {}
    for _, item in ipairs(craftable_item_array) do
        table.insert(item_names, item.name)
    end

    local indices_to_items --[[@type table<integer, ItemDto>]] = {}
    for i, item in ipairs(craftable_item_array) do
        indices_to_items[i] = item
    end

    re.on_draw_ui(function()
        local rules = self.__config_interface:get_rules()

        if imgui.tree_node("MH Stockkeeper") then
            if imgui.begin_table("Stocking Rules", 5, 0, { 0, 0 }, 0) then
                for i, rule in ipairs(rules) do
                    if i > 1 and i < #rules + 1 then
                        imgui.table_next_row(0, 0)
                    end

                    imgui.table_next_column()
                    local item_changed, new_item_index = imgui.combo(
                        "Item " .. i,
                        item_ids_to_craftable_item_indices[rule.item_id],
                        item_names
                    )
                    if item_changed then
                        self.__config_interface:set_rule_item_id(
                            i,
                            indices_to_items[new_item_index].id
                        )
                    end

                    imgui.table_next_column()
                    local quantity_changed, new_quantity = imgui.input_text(
                        "Target quantity " .. i,
                        tostring(rule.target_quantity)
                    )
                    if quantity_changed then
                        self.__config_interface:set_rule_quantity(
                            i,
                            tonumber(new_quantity) --[[@as integer]]
                        )
                        break
                    end

                    imgui.table_next_column()
                    local up_pressed = imgui.button("Move item " .. i .. " up")
                    if up_pressed then
                        self.__config_interface:move_rule_up(i)
                        break
                    end

                    imgui.table_next_column()
                    local down_pressed = imgui.button("Move item " .. i .. " down")
                    if down_pressed then
                        self.__config_interface:move_rule_down(i)
                        break
                    end

                    imgui.table_next_column()
                    local remove_pressed = imgui.button("Remove item " .. i)
                    if remove_pressed then
                        self.__config_interface:remove_rule(i)
                        break
                    end
                end

                imgui.end_table()
            end

            if imgui.begin_table("Actions", 4, 0, { 0, 0 }, 0) then
                imgui.table_next_column()
                if imgui.button("Add Rule") then
                    self.__config_interface:add_rule(Constant.DEFAULT_ITEM_ID)
                end

                imgui.table_next_column()
                if imgui.button("Run Restock") then
                    self:restock_inventory()
                end

                imgui.table_next_column()
                if imgui.button("Save Changes") then
                    self.__config_interface:save()
                end

                imgui.table_next_column()
                if imgui.button("Discard Changes") then
                    self.__config_interface:load()
                end

                imgui.end_table()
            end

            imgui.tree_pop()
        end
    end)

    re.on_config_save(function()
        self.__config_interface:save()
    end)
end

return Script
