--!strict
--[[
    EnvironmentService.luau
    Applies runtime MaterialService overrides for ForgeGUI PBR MaterialVariants
    so Edit and Play sessions preserve consistent asphalt, paver, stucco, and lawn shading.
]]

local MaterialService = game:GetService("MaterialService")

local EnvironmentService = {}

function EnvironmentService.init()
    local mappings = {
        { base = Enum.Material.Asphalt, variant = "Jakarta_AsphaltPBR" },
        { base = Enum.Material.Pavement, variant = "Jakarta_PaverWalkPBR" },
        { base = Enum.Material.Concrete, variant = "Palace_StuccoMarblePBR" },
        { base = Enum.Material.Grass, variant = "Jakarta_GrassLawnPBR" },
    }
    for _, item in ipairs(mappings) do
        if MaterialService:FindFirstChild(item.variant) then
            pcall(function()
                MaterialService:SetBaseMaterialOverride(item.base, item.variant)
            end)
        end
    end
end

return EnvironmentService
