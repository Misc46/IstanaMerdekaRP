--!strict
--[[
    PBRKit.luau
    Registers ForgeGUI-generated & published PBR MaterialVariants into MaterialService
    so roads, pavers, colonial stucco walls, and botanical lawns display crisp PBR depth.
]]

local roblox = require("@lune/roblox")

local PBRKit = {}

export type VariantDef = {
    name: string,
    base: any,
    propName: string,
    colorMap: string,
    normalMap: string,
    roughnessMap: string,
    studsPerTile: number,
    pattern: any,
}

PBRKit.VARIANTS = {
    {
        name = "Jakarta_AsphaltPBR",
        base = roblox.Enum.Material.Asphalt,
        propName = "AsphaltName",
        colorMap = "rbxassetid://121847239698834",
        normalMap = "rbxassetid://96454349470552",
        roughnessMap = "rbxassetid://85491418790403",
        studsPerTile = 12,
        pattern = roblox.Enum.MaterialPattern.Organic,
    },
    {
        name = "Jakarta_PaverWalkPBR",
        base = roblox.Enum.Material.Pavement,
        propName = "PavementName",
        colorMap = "rbxassetid://137705667770840",
        normalMap = "rbxassetid://118505480195446",
        roughnessMap = "rbxassetid://114677342071222",
        studsPerTile = 14,
        pattern = roblox.Enum.MaterialPattern.Regular,
    },
    {
        name = "Palace_StuccoMarblePBR",
        base = roblox.Enum.Material.Concrete,
        propName = "ConcreteName",
        colorMap = "rbxassetid://133949343349573",
        normalMap = "rbxassetid://100826230514189",
        roughnessMap = "rbxassetid://140147274494582",
        studsPerTile = 12,
        pattern = roblox.Enum.MaterialPattern.Organic,
    },
    {
        name = "Jakarta_GrassLawnPBR",
        base = roblox.Enum.Material.Grass,
        propName = "GrassName",
        colorMap = "rbxassetid://83241036381457",
        normalMap = "rbxassetid://101829376967417",
        roughnessMap = "rbxassetid://105090475390082",
        studsPerTile = 16,
        pattern = roblox.Enum.MaterialPattern.Organic,
    },
}

function PBRKit.apply(game: any)
    local materialService = game:GetService("MaterialService")
    materialService.Use2022Materials = true

    for _, def in ipairs(PBRKit.VARIANTS) do
        local existing = materialService:FindFirstChild(def.name)
        if existing then
            existing:Destroy()
        end
        local mv = roblox.Instance.new("MaterialVariant")
        mv.Name = def.name
        mv.BaseMaterial = def.base
        mv.MaterialPattern = def.pattern
        mv.StudsPerTile = def.studsPerTile
        mv.ColorMap = def.colorMap
        mv.NormalMap = def.normalMap
        mv.RoughnessMap = def.roughnessMap
        mv.Parent = materialService
        materialService[def.propName] = def.name
    end
end

return PBRKit
