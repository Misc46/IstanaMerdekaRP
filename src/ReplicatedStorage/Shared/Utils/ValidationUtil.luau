--!strict
--[[
    ValidationUtil.luau
    Input validation and sanitization helpers used on server and client.
]]

local ValidationUtil = {}

function ValidationUtil.isNonEmptyString(value: unknown, maxLength: number?): boolean
    if typeof(value) ~= "string" then
        return false
    end
    local trimmed = string.gsub(value, "^%s*(.-)%s*$", "%1")
    if #trimmed == 0 then
        return false
    end
    if maxLength and #trimmed > maxLength then
        return false
    end
    return true
end

function ValidationUtil.sanitizeText(value: unknown, maxLength: number): string
    if typeof(value) ~= "string" then
        return ""
    end
    local cleaned = string.gsub(value, "[%c]", " ")
    cleaned = string.gsub(cleaned, "^%s*(.-)%s*$", "%1")
    if #cleaned > maxLength then
        cleaned = string.sub(cleaned, 1, maxLength)
    end
    return cleaned
end

function ValidationUtil.isFiniteNumber(value: unknown): boolean
    if typeof(value) ~= "number" then
        return false
    end
    return value == value and value ~= math.huge and value ~= -math.huge
end

function ValidationUtil.validateRange(value: unknown, minVal: number, maxVal: number): boolean
    if not ValidationUtil.isFiniteNumber(value) then
        return false
    end
    local num = value :: number
    return num >= minVal and num <= maxVal
end

function ValidationUtil.isValidEnum(value: unknown, allowed: { [string]: boolean }): boolean
    if typeof(value) ~= "string" then
        return false
    end
    return allowed[value] == true
end

return ValidationUtil
