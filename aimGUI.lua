-- This is a LocalScript for Roblox Studio. Place it in StarterPlayer > StarterPlayerScripts
-- This script creates a GUI with categories for movement, combat, and ESP features.
-- Note: Some features like hitbox expansion and aimbot are client-side only and may not affect server-side gameplay.
-- For the FOV circle, we're using a decal ID for a glow circle crosshair, which is assumed to be a hollow circle. If not suitable, replace with your own asset ID.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CheatMenu"
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 400)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 5)
uiCorner.Parent = mainFrame

-- Category tabs
local tabFrame = Instance.new("Frame")
tabFrame.Size = UDim2.new(1, 0, 0, 50)
tabFrame.BackgroundTransparency = 1
tabFrame.Parent = mainFrame

local movementTab = Instance.new("TextButton")
movementTab.Size = UDim2.new(1/3, 0, 1, 0)
movementTab.Position = UDim2.new(0, 0, 0, 0)
movementTab.Text = "Movement"
movementTab.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
movementTab.TextColor3 = Color3.new(1, 1, 1)
movementTab.Parent = tabFrame

local combatTab = Instance.new("TextButton")
combatTab.Size = UDim2.new(1/3, 0, 1, 0)
combatTab.Position = UDim2.new(1/3, 0, 0, 0)
combatTab.Text = "Combat"
combatTab.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
combatTab.TextColor3 = Color3.new(1, 1, 1)
combatTab.Parent = tabFrame

local espTab = Instance.new("TextButton")
espTab.Size = UDim2.new(1/3, 0, 1, 0)
espTab.Position = UDim2.new(2/3, 0, 0, 0)
espTab.Text = "ESP"
espTab.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
espTab.TextColor3 = Color3.new(1, 1, 1)
espTab.Parent = tabFrame

-- Content frames
local contentSize = UDim2.new(1, 0, 1, -50)
local contentPos = UDim2.new(0, 0, 0, 50)

local movementFrame = Instance.new("Frame")
movementFrame.Size = contentSize
movementFrame.Position = contentPos
movementFrame.BackgroundTransparency = 1
movementFrame.Visible = true
movementFrame.Parent = mainFrame

local combatFrame = Instance.new("Frame")
combatFrame.Size = contentSize
combatFrame.Position = contentPos
combatFrame.BackgroundTransparency = 1
combatFrame.Visible = false
combatFrame.Parent = mainFrame

local espFrame = Instance.new("Frame")
espFrame.Size = contentSize
espFrame.Position = contentPos
espFrame.BackgroundTransparency = 1
espFrame.Visible = false
espFrame.Parent = mainFrame

-- Tab switching
local function showFrame(frame)
    movementFrame.Visible = false
    combatFrame.Visible = false
    espFrame.Visible = false
    frame.Visible = true
end

movementTab.MouseButton1Click:Connect(function()
    showFrame(movementFrame)
end)

combatTab.MouseButton1Click:Connect(function()
    showFrame(combatFrame)
end)

espTab.MouseButton1Click:Connect(function()
    showFrame(espFrame)
end)

-- Helper function for sliders
local function createSlider(parent, labelText, minVal, maxVal, defaultVal, updateFunc)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 30)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Text = labelText .. ": " .. defaultVal
    label.Parent = parent

    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, -20, 0, 20)
    sliderFrame.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    sliderFrame.Parent = parent

    local knob = Instance.new("TextButton")
    knob.Size = UDim2.new(0, 20, 1, 0)
    knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    knob.Text = ""
    knob.Parent = sliderFrame

    local currentVal = defaultVal
    local dragging = false

    knob.MouseButton1Down:Connect(function()
        dragging = true
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    RunService.RenderStepped:Connect(function()
        if dragging then
            local mousePos = UserInputService:GetMouseLocation()
            local rel = math.clamp((mousePos.X - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X, 0, 1)
            knob.Position = UDim2.new(rel, -10, 0, 0)
            currentVal = math.floor(minVal + (maxVal - minVal) * rel)
            label.Text = labelText .. ": " .. currentVal
            updateFunc(currentVal)
        end
    end)

    -- Set default position
    local defaultRel = (defaultVal - minVal) / (maxVal - minVal)
    knob.Position = UDim2.new(defaultRel, -10, 0, 0)

    return label, sliderFrame
end

-- Movement category
local wsLabel, wsSlider = createSlider(movementFrame, "WalkSpeed", 16, 100, 16, function(val)
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = val
    end
end)
wsLabel.Position = UDim2.new(0, 0, 0, 0)
wsSlider.Position = UDim2.new(0, 10, 0, 30)

local jpLabel, jpSlider = createSlider(movementFrame, "JumpPower", 50, 200, 50, function(val)
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.JumpPower = val
    end
end)
jpLabel.Position = UDim2.new(0, 0, 0, 60)
jpSlider.Position = UDim2.new(0, 10, 0, 90)

player.CharacterAdded:Connect(function(char)
    local humanoid = char:WaitForChild("Humanoid")
    humanoid.WalkSpeed = tonumber(wsLabel.Text:match("%d+")) or 16
    humanoid.JumpPower = tonumber(jpLabel.Text:match("%d+")) or 50
end)

-- Combat category
local hbLabel, hbSlider = createSlider(combatFrame, "Hitbox Expander", 1, 7, 1, function(val)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local head = p.Character:FindFirstChild("Head")
            if head then
                head.Size = Vector3.new(val, val, val)
            end
        end
    end
end)
hbLabel.Position = UDim2.new(0, 0, 0, 0)
hbSlider.Position = UDim2.new(0, 10, 0, 30)

-- Aimbot toggle
local aimbotOn = false
local aimbotToggle = Instance.new("TextButton")
aimbotToggle.Size = UDim2.new(1, 0, 0, 30)
aimbotToggle.Position = UDim2.new(0, 0, 0, 60)
aimbotToggle.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
aimbotToggle.TextColor3 = Color3.new(1, 1, 1)
aimbotToggle.Text = "Aimbot: Off"
aimbotToggle.Parent = combatFrame

aimbotToggle.MouseButton1Click:Connect(function()
    aimbotOn = not aimbotOn
    aimbotToggle.Text = "Aimbot: " .. (aimbotOn and "On" or "Off")
end)

-- Simple aimbot implementation (camera aims at closest player within FOV)
local fovRadius = 100  -- Match with FOV circle size / 2
local camera = workspace.CurrentCamera

RunService.RenderStepped:Connect(function()
    if aimbotOn and player.Character then
        local closestDist = math.huge
        local closestTarget = nil
        local screenCenter = camera.ViewportSize / 2

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
                local head = p.Character.Head
                local vector, onScreen = camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(vector.X, vector.Y) - screenCenter).Magnitude
                    if dist < fovRadius and dist < closestDist then
                        closestDist = dist
                        closestTarget = head
                    end
                end
            end
        end

        if closestTarget then
            camera.CFrame = CFrame.lookAt(camera.CFrame.Position, closestTarget.Position)
        end
    end
end)

-- ESP category
local highlights = {}
local boxEspOn = false
local boxEspToggle = Instance.new("TextButton")
boxEspToggle.Size = UDim2.new(1, 0, 0, 30)
boxEspToggle.Position = UDim2.new(0, 0, 0, 0)
boxEspToggle.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
boxEspToggle.TextColor3 = Color3.new(1, 1, 1)
boxEspToggle.Text = "Box ESP: Off"
boxEspToggle.Parent = espFrame

local function updateESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            if boxEspOn then
                if not highlights[p] then
                    local hl = Instance.new("Highlight")
                    hl.OutlineColor = Color3.new(1, 1, 1)
                    hl.FillTransparency = 1
                    hl.Adornee = p.Character
                    hl.Parent = p.Character
                    highlights[p] = hl
                end
            else
                if highlights[p] then
                    highlights[p]:Destroy()
                    highlights[p] = nil
                end
            end
        end
    end
end

boxEspToggle.MouseButton1Click:Connect(function()
    boxEspOn = not boxEspOn
    boxEspToggle.Text = "Box ESP: " .. (boxEspOn and "On" or "Off")
    updateESP()
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(updateESP)
end)

Players.PlayerRemoving:Connect(function(p)
    if highlights[p] then
        highlights[p]:Destroy()
        highlights[p] = nil
    end
end)

for _, p in pairs(Players:GetPlayers()) do
    p.CharacterAdded:Connect(updateESP)
end

-- FOV Circle
local fovCircle = Instance.new("ImageLabel")
fovCircle.Size = UDim2.new(0, 200, 0, 200)  -- Diameter 200px, adjust for desired size
fovCircle.Position = UDim2.new(0.5, -100, 0.5, -100)
fovCircle.BackgroundTransparency = 1
fovCircle.Image = "rbxassetid://10891594364"  -- Glow circle crosshair ID, replace if needed for better match
fovCircle.ImageColor3 = Color3.new(1, 1, 1)
fovCircle.Visible = false
fovCircle.Parent = screenGui

-- FOV Circle toggle
local fovCircleOn = false
local fovToggle = Instance.new("TextButton")
fovToggle.Size = UDim2.new(1, 0, 0, 30)
fovToggle.Position = UDim2.new(0, 0, 0, 40)
fovToggle.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
fovToggle.TextColor3 = Color3.new(1, 1, 1)
fovToggle.Text = "FOV Circle: Off"
fovToggle.Parent = espFrame

fovToggle.MouseButton1Click:Connect(function()
    fovCircleOn = not fovCircleOn
    fovToggle.Text = "FOV Circle: " .. (fovCircleOn and "On" or "Off")
    fovCircle.Visible = fovCircleOn
end)

-- Note: The FOV circle thickness is determined by the image. If it doesn't match 4.5px, adjust the size or find a better image asset.
-- For hitbox expander to work server-side, you'd need server scripts, but this is client-side.
