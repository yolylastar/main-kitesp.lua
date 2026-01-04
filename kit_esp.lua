repeat task.wait() until game:IsLoaded()

local Keybind = shared.Keybind or "RightShift"
local collectionService = game:GetService("CollectionService")
local debris = game:GetService("Debris")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Icons = {
    ["iron"] = "rbxassetid://6850537969",
    ["bee"] = "rbxassetid://7343272839",
    ["natures_essence_1"] = "rbxassetid://11003449842",
    ["thorns"] = "rbxassetid://9134549615",
    ["mushrooms"] = "rbxassetid://9134534696",
    ["wild_flower"] = "rbxassetid://9134545166",
    ["crit_star"] = "rbxassetid://9866757805",
    ["vitality_star"] = "rbxassetid://9866757969"
}

local espobjs = {}
local espfold = Instance.new("Folder")
local gui = Instance.new("ScreenGui", Players.LocalPlayer.PlayerGui)
gui.ResetOnSpawn = false
espfold.Parent = gui

local hidden = false
local connections = {}

local function isKeybindValid(key)
    return Enum.KeyCode[key] ~= nil
end

local function showNotification(message)
    local notification = Instance.new("TextLabel")
    notification.Size = UDim2.new(0, 300, 0, 50)
    notification.Position = UDim2.new(0.5, -150, 0, 50)
    notification.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    notification.TextColor3 = Color3.new(1, 1, 1)
    notification.Font = Enum.Font.SourceSansBold
    notification.TextSize = 20
    notification.Text = message
    notification.AnchorPoint = Vector2.new(0.5, 0)
    notification.Parent = gui
    debris:AddItem(notification, 3)
end

if not isKeybindValid(Keybind) then
    showNotification("Invalid keybind! Defaulting to RightShift.")
    Keybind = "RightShift"
else
    showNotification("Press "..tostring(Keybind).." to show/hide esp")
end

local function espadd(v, icon)
    if not v then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Parent = espfold
    billboard.StudsOffsetWorldSpace = Vector3.new(0, 3, 1.5)
    billboard.Size = UDim2.new(0, 32, 0, 32)
    billboard.AlwaysOnTop = true
    billboard.Adornee = v

    local image = Instance.new("ImageLabel")
    image.BackgroundTransparency = 0.5
    image.BorderSizePixel = 0
    image.Image = Icons[icon] or ""
    image.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    image.Size = UDim2.new(0, 32, 0, 32)
    image.AnchorPoint = Vector2.new(0.5, 0.5)
    image.Parent = billboard

    local uicorner = Instance.new("UICorner")
    uicorner.CornerRadius = UDim.new(0, 4)
    uicorner.Parent = image

    espobjs[v] = billboard
end

local function deathAdderEsp(v)
    if not v then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Parent = espfold
    billboard.Size = UDim2.new(0, 18, 0, 18)
    billboard.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = v

    local circle = Instance.new("Frame")
    circle.Size = UDim2.fromScale(1,1)
    circle.BackgroundColor3 = Color3.fromRGB(170, 90, 255)
    circle.BorderSizePixel = 0
    circle.Parent = billboard

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = circle

    espobjs[v] = billboard
end

local function reset()
    for _, v in pairs(connections) do
        pcall(function() v:Disconnect() end)
    end
    table.clear(connections)
    espfold:ClearAllChildren()
    table.clear(espobjs)
end

local function addKit(tag, icon, custom, deathAdder)
    if not custom then
        table.insert(connections,
            collectionService:GetInstanceAddedSignal(tag):Connect(function(v)
                if deathAdder then
                    deathAdderEsp(v.PrimaryPart)
                else
                    espadd(v.PrimaryPart, icon)
                end
            end)
        )
        table.insert(connections,
            collectionService:GetInstanceRemovedSignal(tag):Connect(function(v)
                if v.PrimaryPart and espobjs[v.PrimaryPart] then
                    espobjs[v.PrimaryPart]:Destroy()
                    espobjs[v.PrimaryPart] = nil
                end
            end)
        )
        for _, v in pairs(collectionService:GetTagged(tag)) do
            if deathAdder then
                deathAdderEsp(v.PrimaryPart)
            else
                espadd(v.PrimaryPart, icon)
            end
        end
    else
        local function check(v)
            if v.Name == tag and v:IsA("Model") then
                if deathAdder then
                    deathAdderEsp(v.PrimaryPart)
                else
                    espadd(v.PrimaryPart, icon)
                end
            end
        end
        table.insert(connections, workspace.ChildAdded:Connect(check))
        table.insert(connections, workspace.ChildRemoved:Connect(function(v)
            pcall(function()
                if v.PrimaryPart and espobjs[v.PrimaryPart] then
                    espobjs[v.PrimaryPart]:Destroy()
                    espobjs[v.PrimaryPart] = nil
                end
            end)
        end))
        for _, v in pairs(workspace:GetChildren()) do
            check(v)
        end
    end
end

local function recreateESP()
    reset()
    addKit("hidden-metal", "iron")
    addKit("bee", "bee")
    addKit("treeOrb", "natures_essence_1")
    addKit("Thorns", "thorns", true)
    addKit("Mushrooms", "mushrooms", true)
    addKit("Flower", "wild_flower", true)
    addKit("CritStar", "crit_star", true)
    addKit("VitalityStar", "vitality_star", true)
    addKit("DeathAdder", nil, true, true)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode[Keybind] then
        if hidden then
            recreateESP()
            hidden = false
        else
            reset()
            hidden = true
        end
    end
end)

recreateESP()
