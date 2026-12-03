--!strict
--[[
    MathUtil.luau
    Numeric formatting (Indonesian Rupiah), clamping, interpolation, and time formatting.
]]

local MathUtil = {}

function MathUtil.clamp(value: number, minVal: number, maxVal: number): number
    if value < minVal then
        return minVal
    end
    if value > maxVal then
        return maxVal
    end
    return value
end

function MathUtil.lerp(a: number, b: number, t: number): number
    return a + (b - a) * MathUtil.clamp(t, 0, 1)
end

function MathUtil.formatRupiah(amount: number): string
    local rounded = math.floor(amount + 0.5)
    local isNegative = rounded < 0
    local absStr = tostring(math.abs(rounded))
    local formatted = absStr
    while true do
        local nextStr, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1.%2")
        formatted = nextStr
        if count == 0 then
            break
        end
    end
    if isNegative then
        return "-Rp " .. formatted
    end
    return "Rp " .. formatted
end

function MathUtil.formatNumber(amount: number): string
    local rounded = math.floor(amount + 0.5)
    local formatted = tostring(rounded)
    while true do
        local nextStr, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
        formatted = nextStr
        if count == 0 then
            break
        end
    end
    return formatted
end

function MathUtil.formatDuration(totalSeconds: number): string
    local clamped = math.max(0, math.floor(totalSeconds))
    local minutes = math.floor(clamped / 60)
    local seconds = clamped % 60
    return string.format("%02d:%02d", minutes, seconds)
end

function MathUtil.getUtcDayNumber(unixTimestamp: number?): number
    local ts = unixTimestamp or os.time()
    return math.floor(ts / 86400)
end

return MathUtil
