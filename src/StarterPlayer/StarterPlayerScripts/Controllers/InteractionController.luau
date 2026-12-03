--!strict
--[[
    InteractionController.luau
    Client visual feedback for metal detectors, presidential decrees, and escort waypoints.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local Controller = {}

function Controller.init(onToast: (string, string) -> ())
    Remotes.getEvent("MetalDetectorTriggered").OnClientEvent:Connect(function(data)
        if data and data.alarm then
            onToast("SECURITY SCANNER", "Metal detector alarm triggered! Please present clearance.")
        else
            onToast("SECURITY SCANNER", "Screening passed.")
        end
    end)

    Remotes.getEvent("PresidentialDecreeIssued").OnClientEvent:Connect(function(decree)
        if decree then
            onToast(decree.number or "KEPPRES", string.format("%s — %s", decree.title, decree.body))
        end
    end)

    Remotes.getEvent("NationalAwardGranted").OnClientEvent:Connect(function(award)
        if award then
            onToast("STATE HONOR", string.format("%s received %s!", award.recipientName, award.name))
        end
    end)

    Remotes.getEvent("CampaignSpeechBroadcast").OnClientEvent:Connect(function(data)
        if data then
            onToast("SPEECH: " .. data.speaker, data.speech)
        end
    end)
end

return Controller
