local StockingRuleDto = require("mh-stockkeeper.dto.stocking-rule-dto")

---@class ConfigDto
---@field rules StockingRuleDto[]
local ConfigDto = {}

---@param rules StockingRuleDto[]
---@return ConfigDto
function ConfigDto:new(rules)
    self.__index = self
    return setmetatable({ rules = rules }, self)
end

---@param item_id integer
function ConfigDto:add_rule(item_id)
    table.insert(
        self.rules,
        StockingRuleDto:new(item_id, 0)
    )
end

---@param i integer
---@param item_id integer
function ConfigDto:set_rule_item_id(i, item_id)
    self.rules[i].item_id = item_id
end

---@param i integer
---@param quantity integer
function ConfigDto:set_rule_quantity(i, quantity)
    self.rules[i].target_quantity = quantity
end

---@param i integer
function ConfigDto:move_rule_up(i)
    if #self.rules < 2 or i == 1 then
        return
    end

    local rule = self.rules[i]
    local other_rule = self.rules[i - 1]

    self.rules[i - 1] = rule
    self.rules[i] = other_rule
end

---@param i integer
function ConfigDto:move_rule_down(i)
    if #self.rules < 2 or i == #self.rules then
        return
    end

    local rule = self.rules[i]
    local other_rule = self.rules[i + 1]

    self.rules[i + 1] = rule
    self.rules[i] = other_rule
end

---@param i integer
function ConfigDto:remove_rule(i)
    local filtered_rules --[=[@type StockingRuleDto[]]=] = {}
    for j, rule in ipairs(self.rules) do
        if i ~= j then
            table.insert(filtered_rules, rule)
        end
    end

    self.rules = filtered_rules
end

return ConfigDto
