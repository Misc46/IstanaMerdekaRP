--!strict
--[[
    ClientBootstrap.client.luau
    Initializes all client UI controllers after fetching initial server state.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local Controllers = script.Parent:WaitForChild("Controllers")
local UIFolder = script.Parent:WaitForChild("UI")
local UIHelper = require(UIFolder.UIHelper)

local MainMenuController = require(Controllers.MainMenuController)
local HUDController = require(Controllers.HUDController)
local PresidentialUIController = require(Controllers.PresidentialUIController)
local CabinetUIController = require(Controllers.CabinetUIController)
local PaspampresUIController = require(Controllers.PaspampresUIController)
local VehicleMotorcadeController = require(Controllers.VehicleMotorcadeController)
local ElectionUIController = require(Controllers.ElectionUIController)
local UniformShopController = require(Controllers.UniformShopController)
local AnimationController = require(Controllers.AnimationController)
local InteractionController = require(Controllers.InteractionController)
local GPSController = require(Controllers.GPSController)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "IstanaMerdekaUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

UIHelper.applyResponsiveScale(screenGui)

local initialState = Remotes.getFunction("GetInitialState"):InvokeServer() or {}

local function onToast(title: string, msg: string)
    HUDController.pushToast(title, msg)
end

MainMenuController.init(screenGui, initialState, onToast, ElectionUIController.toggle, GPSController.toggle)
PresidentialUIController.init(screenGui, initialState, onToast)
CabinetUIController.init(screenGui, initialState, onToast)
PaspampresUIController.init(screenGui, initialState, onToast)
VehicleMotorcadeController.init(screenGui, initialState, onToast)
ElectionUIController.init(screenGui, initialState, onToast)
UniformShopController.init(screenGui, initialState, onToast)
AnimationController.init(screenGui)
InteractionController.init(onToast)
GPSController.init(screenGui, onToast)

local panelCallbacks = {
    Menu = MainMenuController.toggle,
    GPS = GPSController.toggle,
    President = PresidentialUIController.toggle,
    Cabinet = CabinetUIController.toggle,
    Paspampres = PaspampresUIController.toggle,
    Vehicles = VehicleMotorcadeController.toggle,
    Elections = ElectionUIController.toggle,
    Uniforms = UniformShopController.toggle,
    Animations = AnimationController.toggle,
}

HUDController.init(screenGui, initialState, panelCallbacks)

Remotes.getEvent("OpenPanel").OnClientEvent:Connect(function(panelName)
    if typeof(panelName) == "string" and panelCallbacks[panelName] then
        panelCallbacks[panelName]()
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.M then
        MainMenuController.toggle()
    elseif input.KeyCode == Enum.KeyCode.G then
        GPSController.toggle()
    end
end)
