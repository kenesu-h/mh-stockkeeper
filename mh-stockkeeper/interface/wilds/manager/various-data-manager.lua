local ExternalItemDto = require("mh-stockkeeper.dto.external.item-dto")
local ExternalRecipeDto = require("mh-stockkeeper.dto.external.recipe-dto")

---@class VariousDataManager
---@field __singleton REManagedObject
local VariousDataManager = {}

---@param singleton REManagedObject
---@return VariousDataManager
function VariousDataManager:new(singleton)
    self.__index = self
    return setmetatable({ __singleton = singleton }, self)
end

---@return VariousDataManager
function VariousDataManager:from_sdk()
    return VariousDataManager:new(
        sdk.get_managed_singleton("app.VariousDataManager")
    )
end

---@return ExternalItemDto[]
function VariousDataManager:get_items()
    local raw_items = self.__singleton
        :get_field("_Setting")
        :get_field("_ItemSetting")
        :get_field("_ExternalItem")
        :get_field("_Values")

    local item_dtos --[=[@type ExternalItemDto[]]=] = {}
    for _, item in pairs(raw_items) do
        table.insert(
            item_dtos,
            ExternalItemDto:new(
                item._integer,
                item._RawName,
                item._Infinit
            )
        )
    end

    return item_dtos
end

---@return ExternalRecipeDto[]
function VariousDataManager:get_recipes()
    local recipes = self.__singleton
        :get_field("_Setting")
        :get_field("_ItemSetting")
        :get_field("_ItemRecipe")
        :get_field("_Values")

    local recipe_dtos --[=[@type ExternalRecipeDto[]]=] = {}
    for _, recipe in pairs(recipes) do
        local left_ingredient_id = recipe
            :get_field("_Item")[0]
            :get_field("value__")

        local right_ingredient_id = recipe
            :get_field("_Item")[0]
            :get_field("value__")

        local result_id = recipe._ResultItem

        table.insert(
            recipe_dtos,
            ExternalRecipeDto:new(
                left_ingredient_id,
                right_ingredient_id,
                result_id,
                recipe
            )
        )
    end

    return recipe_dtos
end

return VariousDataManager
