--!strict
--[[
    ThemeConfig.luau
    Curated Indonesian Presidential State color tokens, typography, and spacing.
]]

local ThemeConfig = {}

ThemeConfig.Colors = {
    Navy = Color3.fromRGB(15, 27, 45),
    NavyLight = Color3.fromRGB(24, 41, 68),
    Slate = Color3.fromRGB(30, 41, 59),
    Marble = Color3.fromRGB(248, 247, 244),
    Gold = Color3.fromRGB(201, 162, 39),
    GoldBright = Color3.fromRGB(234, 179, 8),
    Merah = Color3.fromRGB(185, 28, 28),
    Emerald = Color3.fromRGB(21, 128, 61),
    Amber = Color3.fromRGB(217, 119, 6),
    TextLight = Color3.fromRGB(248, 250, 252),
    TextMuted = Color3.fromRGB(148, 163, 184),
    Border = Color3.fromRGB(51, 65, 85),
    Overlay = Color3.fromRGB(8, 13, 23),
}

ThemeConfig.Fonts = {
    Header = Enum.Font.GothamBold,
    Subheader = Enum.Font.GothamMedium,
    Body = Enum.Font.Gotham,
}

return ThemeConfig
