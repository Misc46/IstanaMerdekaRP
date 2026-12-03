--!strict
--[[
    ThemeConfig.luau
    Curated modern dark-obsidian Indonesian state palette and typography tokens.
]]

local ThemeConfig = {}

ThemeConfig.Colors = {
    Obsidian = Color3.fromRGB(11, 15, 24),
    Navy = Color3.fromRGB(16, 22, 34),
    NavyLight = Color3.fromRGB(24, 33, 49),
    Slate = Color3.fromRGB(30, 41, 59),
    Marble = Color3.fromRGB(248, 247, 244),
    Gold = Color3.fromRGB(234, 184, 64),
    GoldBright = Color3.fromRGB(250, 204, 21),
    Merah = Color3.fromRGB(210, 42, 42),
    Emerald = Color3.fromRGB(34, 197, 94),
    Amber = Color3.fromRGB(217, 119, 6),
    TextLight = Color3.fromRGB(241, 245, 249),
    TextMuted = Color3.fromRGB(148, 163, 184),
    Border = Color3.fromRGB(48, 62, 84),
    Overlay = Color3.fromRGB(7, 10, 17),
}

ThemeConfig.Fonts = {
    Header = Enum.Font.GothamBold,
    Subheader = Enum.Font.GothamMedium,
    Body = Enum.Font.Gotham,
}

return ThemeConfig
