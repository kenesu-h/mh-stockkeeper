local Class = {}

---@param class table
---@return table
function Class.super(class)
    return (getmetatable(class) or {}).__index
end

return Class
