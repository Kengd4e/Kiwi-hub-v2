-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Settings
local AimLockEnabled = false
local ESPEnabled = true
local AimLineEnabled = true
local FOVEnabled = true
local WallCheckEnabled = true
local FOVRadius = 150
local TeamCheck = true
local UIVisible = true
local UILocked = false

-- ScreenGui
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "AimLockUI"

-- Main Frame
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Position = UDim2.new(0, 20, 0, 50)
MainFrame.BackgroundColor3 = Color3.fromRGB(255,255,255)
MainFrame.BorderSizePixel = 1
MainFrame.Size = UDim2.new(0, 220, 0, 310)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.BackgroundTransparency = 0.1

-- Function to create toggle buttons with emoji
local function CreateToggleButton(name, emoji, initialState, yPos, callback)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0, 200, 0, 35)
    btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.Text = emoji.." "..name
    btn.BackgroundColor3 = initialState and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
    btn.TextColor3 = Color3.fromRGB(0,0,0)
    btn.TextScaled = true
    btn.Font = Enum.Font.SourceSansBold
    btn.MouseButton1Click:Connect(function()
        initialState = not initialState
        btn.BackgroundColor3 = initialState and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
        callback(initialState)
    end)
    return btn
end

-- Buttons
local AimLockBtn = CreateToggleButton("AimLock", "🎯", AimLockEnabled, 10, function(state) AimLockEnabled = state end)
local ESPBtn = CreateToggleButton("ESP Highlight", "🖍️", ESPEnabled, 55, function(state) ESPEnabled = state end)
local AimLineBtn = CreateToggleButton("AimLine", "🔴", AimLineEnabled, 100, function(state) AimLineEnabled = state end)
local FOVBtn = CreateToggleButton("FOV Circle", "⭕", FOVEnabled, 145, function(state) FOVEnabled = state end)
local WallCheckBtn = CreateToggleButton("WallCheck", "🧱", WallCheckEnabled, 190, function(state) WallCheckEnabled = state end)

-- Lock UI Button
local LockUIButton = Instance.new("TextButton", MainFrame)
LockUIButton.Size = UDim2.new(0, 200, 0, 30)
LockUIButton.Position = UDim2.new(0, 10, 0, 235)
LockUIButton.Text = "🔒 Lock UI"
LockUIButton.BackgroundColor3 = Color3.fromRGB(150,150,150)
LockUIButton.TextColor3 = Color3.fromRGB(0,0,0)
LockUIButton.TextScaled = true
LockUIButton.Font = Enum.Font.SourceSansBold
LockUIButton.MouseButton1Click:Connect(function()
    UILocked = not UILocked
    MainFrame.Draggable = not UILocked
    LockUIButton.Text = UILocked and "🔓 Unlock UI" or "🔒 Lock UI"
end)

-- FOV Slider
local SliderFrame = Instance.new("Frame", MainFrame)
SliderFrame.Size = UDim2.new(0, 200, 0, 30)
SliderFrame.Position = UDim2.new(0, 10, 0, 270)
SliderFrame.BackgroundColor3 = Color3.fromRGB(200,200,200)
SliderFrame.BorderSizePixel = 0

local SliderLabel = Instance.new("TextLabel", SliderFrame)
SliderLabel.Size = UDim2.new(0.3,0,1,0)
SliderLabel.Text = "FOV"
SliderLabel.TextColor3 = Color3.fromRGB(0,0,0)
SliderLabel.BackgroundTransparency = 1
SliderLabel.TextScaled = true

local SliderButton = Instance.new("Frame", SliderFrame)
SliderButton.Size = UDim2.new(FOVRadius/500, 0, 1, 0)
SliderButton.BackgroundColor3 = Color3.fromRGB(0,255,0)

SliderFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mouse = game.Players.LocalPlayer:GetMouse()
        local function MoveSlider()
            local pos = math.clamp(mouse.X - SliderFrame.AbsolutePosition.X, 0, SliderFrame.AbsoluteSize.X)
            FOVRadius = math.clamp((pos/SliderFrame.AbsoluteSize.X)*500, 20, 500)
            SliderButton.Size = UDim2.new(pos/SliderFrame.AbsoluteSize.X, 0, 1, 0)
        end
        local moveConn
        moveConn = mouse.Move:Connect(MoveSlider)
        local endConn
        endConn = UserInputService.InputEnded:Connect(function(endInput)
            if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
                moveConn:Disconnect()
                endConn:Disconnect()
            end
        end)
    end
end)

-- Separate Toggle UI Button
local ToggleUIButton = Instance.new("TextButton", ScreenGui)
ToggleUIButton.Size = UDim2.new(0, 100, 0, 30)
ToggleUIButton.Position = UDim2.new(0, 20, 0, 20)
ToggleUIButton.Text = "👁️ UI"
ToggleUIButton.BackgroundColor3 = Color3.fromRGB(150,150,150)
ToggleUIButton.TextColor3 = Color3.fromRGB(0,0,0)
ToggleUIButton.TextScaled = true
ToggleUIButton.Font = Enum.Font.SourceSansBold
ToggleUIButton.MouseButton1Click:Connect(function()
    UIVisible = not UIVisible
    MainFrame.Visible = UIVisible
end)

-- FOV Circle
local FOVCircle = Instance.new("Frame", ScreenGui)
FOVCircle.Size = UDim2.new(0, FOVRadius*2, 0, FOVRadius*2)
FOVCircle.Position = UDim2.new(0.5, -FOVRadius, 0.5, -FOVRadius)
FOVCircle.BackgroundColor3 = Color3.fromRGB(0,255,0)
FOVCircle.BackgroundTransparency = 0.7
FOVCircle.BorderSizePixel = 1
FOVCircle.Visible = FOVEnabled
FOVCircle.AnchorPoint = Vector2.new(0.5,0.5)

-- ESP Highlight Table
local HighlightESP = {}

-- Functions
local function CanSeeTarget(targetHead)
    if not WallCheckEnabled then return true end
    local ray = Ray.new(Camera.CFrame.Position, (targetHead.Position - Camera.CFrame.Position).Unit * 500)
    local hitPart, hitPos = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    return hitPart == targetHead or hitPart == nil
end

local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = FOVRadius
    local visible = false

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            if TeamCheck and player.Team == LocalPlayer.Team then
                continue
            end
            local head = player.Character.Head
            local canSee = CanSeeTarget(head)
            local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
            if onScreen then
                local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestPlayer = player
                    visible = canSee
                end
            end
        end
    end
    return closestPlayer, visible
end

-- Update ESP
local function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if not HighlightESP[player] then
                local highlight = Instance.new("Highlight")
                highlight.Adornee = player.Character
                highlight.FillColor = Color3.fromRGB(255,0,0)
                highlight.FillTransparency = 0.5
                highlight.OutlineTransparency = 0
                highlight.Parent = Camera
                HighlightESP[player] = highlight
            end
        end
    end
    for player, highlight in pairs(HighlightESP) do
        if not player.Parent or not player.Character then
            highlight:Destroy()
            HighlightESP[player] = nil
        end
    end
end

-- Main loop
RunService.RenderStepped:Connect(function()
    FOVCircle.Visible = FOVEnabled
    if ESPEnabled then UpdateESP() else
        for _, h in pairs(HighlightESP) do h:Destroy() end
        HighlightESP = {}
    end

    local target, canSee = GetClosestPlayer()
    if FOVEnabled then
        if target then
            FOVCircle.BackgroundColor3 = canSee and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
        else
            FOVCircle.BackgroundColor3 = Color3.fromRGB(0,255,0)
        end
        FOVCircle.Size = UDim2.new(0, FOVRadius*2, 0, FOVRadius*2)
        FOVCircle.Position = UDim2.new(0.5, -FOVRadius, 0.5, -FOVRadius)
    end

    if AimLockEnabled and target and target.Character and target.Character:FindFirstChild
