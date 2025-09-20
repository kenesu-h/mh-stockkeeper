local Constant = require("mh-stockkeeper.constant")
local Config = require("mh-stockkeeper.dto.config-dto")

---@class ConfigInterface
---@field __config ConfigDto
local ConfigInterface = {}

---@param config ConfigDto
---@return ConfigInterface
function ConfigInterface:new(config)
    self.__index = self
    return setmetatable({ __config = config }, self)
end

function ConfigInterface:save()
    json.dump_file(Constant.CONFIG_PATH, {
        ["rules"] = self.__config.rules
    })
end

function ConfigInterface:load()
    local loaded = json.load_file(Constant.CONFIG_PATH)
    if loaded then
        self.__config = Config:new(loaded)
    end
end

---@return StockingRuleDto[]
function ConfigInterface:get_rules()
    return self.__config.rules
end

---@return table<integer, StockingRuleDto>
function ConfigInterface:get_rules_map()
    local rules = {}
    for _, rule in ipairs(self.__config.rules) do
        rules[rule.item_id] = rule
    end

    return rules
end

---@param item_id integer
function ConfigInterface:add_rule(item_id)
    self.__config:add_rule(item_id)
end

---@param i integer
---@param item_id integer
function ConfigInterface:set_rule_item_id(i, item_id)
    print(item_id)
    self.__config:set_rule_item_id(i, item_id)
end

---@param i integer
---@param quantity integer
function ConfigInterface:set_rule_quantity(i, quantity)
    self.__config:set_rule_quantity(i, quantity)
end

---@param i integer
function ConfigInterface:move_rule_up(i)
    self.__config:move_rule_up(i)
end

---@param i integer
function ConfigInterface:move_rule_down(i)
    self.__config:move_rule_down(i)
end

---@param i integer
function ConfigInterface:remove_rule(i)
    self.__config:remove_rule(i)
end

return ConfigInterface
