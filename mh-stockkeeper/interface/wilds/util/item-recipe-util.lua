local StockType = require("mh-stockkeeper.enum.stock-type")

---@class ItemRecipeUtil
---@field __definition RETypeDefinition
local ItemRecipeUtil = {}

---@param definition RETypeDefinition
---@return ItemRecipeUtil
function ItemRecipeUtil:new(definition)
    self.__index = self
    return setmetatable({ __definition = definition }, self)
end

---@return ItemRecipeUtil
function ItemRecipeUtil:from_sdk()
    return ItemRecipeUtil:new(
        sdk.find_type_definition("app.ItemRecipeUtil")
    )
end

---@param recipe RecipeDto
---@param amount integer
function ItemRecipeUtil:craft(recipe, amount)
    return self.__definition
        :get_method(
            "craft(app.user_data.cItemRecipe.cData, app.ItemUtil.STOCK_TYPE, System.Int16)"
        )
        :call(nil, recipe.reference, StockType.BOX, amount)
end

return ItemRecipeUtil
