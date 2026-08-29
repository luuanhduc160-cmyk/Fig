-- Ultimate & Lite FPS Booster, Black Screen, Stats Toggle & Auto Refresh Custom GUI (Modern Gray Edition + Gray Glow)
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local localPlayer = Players.LocalPlayer

local currentMode = "OFF" -- "OFF", "LITE", "ULTRA"
local isBlackScreenActive = false
local isGuiVisible = true
local isStatsVisible = true

local originalLightingProps = {
    GlobalShadows = Lighting.GlobalShadows,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    Brightness = Lighting.Brightness,
}
local removedLightingChildren = {}
local originalPartsData = {}
local connections = {}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomFixLagGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 2147483647

local success = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not success then
    ScreenGui.Parent = localPlayer:WaitForChild("PlayerGui")
end

local BlackScreenFrame = Instance.new("Frame")
BlackScreenFrame.Name = "BlackScreenFrame"
BlackScreenFrame.Size = UDim2.new(2, 0, 2, 0)
BlackScreenFrame.Position = UDim2.new(-0.5, 0, -0.5, 0)
BlackScreenFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BlackScreenFrame.BorderSizePixel = 0
BlackScreenFrame.Visible = false
BlackScreenFrame.ZIndex = 1
BlackScreenFrame.Parent = ScreenGui

local ActionText = Instance.new("TextLabel")
ActionText.Size = UDim2.new(1, 0, 1, 0)
ActionText.BackgroundTransparency = 1
ActionText.Text = "work"
ActionText.TextColor3 = Color3.fromRGB(150, 150, 150)
ActionText.TextSize = 32
ActionText.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
ActionText.ZIndex = 2
ActionText.Parent = BlackScreenFrame

-- Hàm hỗ trợ tạo hiệu ứng Glow xám (Drop Shadow)
local function addGrayGlow(parent, sizeOffset, transparency)
    local glow = Instance.new("ImageLabel")
    glow.Name = "GrayGlow"
    glow.AnchorPoint = Vector2.new(0.5, 0.5)
    glow.BackgroundTransparency = 1
    glow.Position = UDim2.new(0.5, 0, 0.5, 0)
    glow.Size = UDim2.new(1, sizeOffset, 1, sizeOffset)
    glow.ZIndex = parent.ZIndex - 1
    glow.Image = "rbxassetid://6015897843" -- Ảnh shadow mềm mờ chuẩn của Roblox
    glow.ImageColor3 = Color3.fromRGB(60, 60, 60)
    glow.ImageTransparency = transparency or 0.6
    glow.ScaleType = Enum.ScaleType.Slice
    glow.SliceCenter = Rect.new(49, 49, 450, 450)
    glow.Parent = parent
    return glow
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 230, 0, 265)
MainFrame.Position = UDim2.new(0.5, -115, 0.4, -132)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui

addGrayGlow(MainFrame, 40, 0.5)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(50, 50, 50)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "FPS BOOSTER PANEL"
Title.TextColor3 = Color3.fromRGB(180, 180, 180)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.ZIndex = 11
Title.Parent = MainFrame

local ToggleModeBtn = Instance.new("TextButton")
ToggleModeBtn.Name = "ToggleModeBtn"
ToggleModeBtn.Size = UDim2.new(0.9, 0, 0, 36)
ToggleModeBtn.Position = UDim2.new(0.05, 0, 0, 45)
ToggleModeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ToggleModeBtn.Text = "Fix Lag: OFF"
ToggleModeBtn.TextColor3 = Color3.fromRGB(170, 170, 170)
ToggleModeBtn.TextSize = 12
ToggleModeBtn.Font = Enum.Font.GothamSemibold
ToggleModeBtn.ZIndex = 11
ToggleModeBtn.Parent = MainFrame

local ModeStroke = Instance.new("UIStroke")
ModeStroke.Color = Color3.fromRGB(60, 60, 60)
ModeStroke.Thickness = 1
ModeStroke.Parent = ToggleModeBtn

local UICornerMode = Instance.new("UICorner")
UICornerMode.CornerRadius = UDim.new(0, 6)
UICornerMode.Parent = ToggleModeBtn

local ToggleBlackBtn = Instance.new("TextButton")
ToggleBlackBtn.Name = "ToggleBlackBtn"
ToggleBlackBtn.Size = UDim2.new(0.9, 0, 0, 36)
ToggleBlackBtn.Position = UDim2.new(0.05, 0, 0, 90)
ToggleBlackBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ToggleBlackBtn.Text = "Black Screen: OFF"
ToggleBlackBtn.TextColor3 = Color3.fromRGB(170, 170, 170)
ToggleBlackBtn.TextSize = 12
ToggleBlackBtn.Font = Enum.Font.GothamSemibold
ToggleBlackBtn.ZIndex = 11
ToggleBlackBtn.Parent = MainFrame

local BlackStroke = Instance.new("UIStroke")
BlackStroke.Color = Color3.fromRGB(60, 60, 60)
BlackStroke.Thickness = 1
BlackStroke.Parent = ToggleBlackBtn

local UICornerBlack = Instance.new("UICorner")
UICornerBlack.CornerRadius = UDim.new(0, 6)
UICornerBlack.Parent = ToggleBlackBtn

local ToggleStatsBtn = Instance.new("TextButton")
ToggleStatsBtn.Name = "ToggleStatsBtn"
ToggleStatsBtn.Size = UDim2.new(0.9, 0, 0, 36)
ToggleStatsBtn.Position = UDim2.new(0.05, 0, 0, 135)
ToggleStatsBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
ToggleStatsBtn.Text = "Stat Info: ON"
ToggleStatsBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
ToggleStatsBtn.TextSize = 12
ToggleStatsBtn.Font = Enum.Font.GothamSemibold
ToggleStatsBtn.ZIndex = 11
ToggleStatsBtn.Parent = MainFrame

local StatsToggleStroke = Instance.new("UIStroke")
StatsToggleStroke.Color = Color3.fromRGB(80, 80, 80)
StatsToggleStroke.Thickness = 1
StatsToggleStroke.Parent = ToggleStatsBtn

local UICornerStatsToggle = Instance.new("UICorner")
UICornerStatsToggle.CornerRadius = UDim.new(0, 6)
UICornerStatsToggle.Parent = ToggleStatsBtn

local ModeLabel = Instance.new("TextLabel")
ModeLabel.Size = UDim2.new(0.9, 0, 0, 30)
ModeLabel.Position = UDim2.new(0.05, 0, 0, 180)
ModeLabel.BackgroundTransparency = 1
ModeLabel.Text = "Mode: None"
ModeLabel.TextColor3 = Color3.fromRGB(140, 140, 140)
ModeLabel.TextSize = 11
ModeLabel.Font = Enum.Font.Gotham
ModeLabel.ZIndex = 11
ModeLabel.Parent = MainFrame

local ToggleGuiBtn = Instance.new("TextButton")
ToggleGuiBtn.Name = "ToggleGuiBtn"
ToggleGuiBtn.Size = UDim2.new(0, 42, 0, 42)
ToggleGuiBtn.Position = UDim2.new(0.5, -21, 0.1, 0)
ToggleGuiBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
ToggleGuiBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
ToggleGuiBtn.Text = "UI"
ToggleGuiBtn.TextSize = 13
ToggleGuiBtn.Font = Enum.Font.GothamBold
ToggleGuiBtn.ZIndex = 20
ToggleGuiBtn.Active = true
ToggleGuiBtn.Draggable = true
ToggleGuiBtn.Parent = ScreenGui

addGrayGlow(ToggleGuiBtn, 30, 0.5)

local GuiBtnStroke = Instance.new("UIStroke")
GuiBtnStroke.Color = Color3.fromRGB(60, 60, 60)
GuiBtnStroke.Thickness = 1.5
GuiBtnStroke.Parent = ToggleGuiBtn

local UICornerGui = Instance.new("UICorner")
UICornerGui.CornerRadius = UDim.new(1, 0)
UICornerGui.Parent = ToggleGuiBtn

local StatsFrame = Instance.new("TextLabel")
StatsFrame.Name = "StatsFrame"
StatsFrame.Size = UDim2.new(0, 180, 0, 80)
StatsFrame.Position = UDim2.new(0.05, 0, 0.4, 0)
StatsFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
StatsFrame.BackgroundTransparency = 0.3
StatsFrame.BorderSizePixel = 0
StatsFrame.TextColor3 = Color3.fromRGB(170, 170, 170)
StatsFrame.TextSize = 12
StatsFrame.Font = Enum.Font.GothamSemibold
StatsFrame.TextXAlignment = Enum.TextXAlignment.Left
StatsFrame.TextYAlignment = Enum.TextYAlignment.Top
StatsFrame.Active = true
StatsFrame.Draggable = true
StatsFrame.ZIndex = 15
StatsFrame.Parent = ScreenGui

addGrayGlow(StatsFrame, 35, 0.5)

local StatsStroke = Instance.new("UIStroke")
StatsStroke.Color = Color3.fromRGB(45, 45, 45)
StatsStroke.Thickness = 1
StatsStroke.Parent = StatsFrame

local StatsCorner = Instance.new("UICorner")
StatsCorner.CornerRadius = UDim.new(0, 8)
StatsCorner.Parent = StatsFrame

task.spawn(function()
    while true do
        local startTime = os.clock()
        
        local currentFps = 0
        pcall(function()
            currentFps = math.floor(1 / RunService.RenderStepped:Wait())
        end)
        
        local ping = 0
        pcall(function()
            ping = math.floor(localPlayer:GetNetworkPing() * 1000)
        end)
        
        local cpuUsage = 0
        pcall(function()
            cpuUsage = math.floor(Stats:GetTotalMemoryUsageMb())
        end)

        StatsFrame.Text = string.format(
            "  STATS INFO\n" ..
            "  • FPS: %d\n" ..
            "  • Ping: %d ms\n" ..
            "  • CPU / Mem: %d MB",
            currentFps, ping, cpuUsage
        )
        
        local elapsed = os.clock() - startTime
        if elapsed < 0.01 then
            task.wait(0.01 - elapsed)
        else
            task.wait()
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if currentMode ~= "OFF" then
            task.wait(59)
            if currentMode ~= "OFF" then
                pcall(function()
                    TeleportService:Teleport(game.PlaceId, localPlayer)
                end)
            end
        end
    end
end)

local function applyLiteOptimization()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.FogStart = 9e9
    Lighting.Brightness = 2

    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") or v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") then
            table.insert(removedLightingChildren, v)
            v.Parent = nil
        end
    end

    if Terrain then
        Terrain.WaterWaveSize = 0
        Terrain.WaterWaveSpeed = 0
        Terrain.WaterTransparency = 0.5
    end

    settings().Rendering.QualityLevel = Enum.QualityLevel.Level05

    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("Beam") then
            v:Destroy()
        end
    end
end

local function applyUltraOptimization()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.FogStart = 9e9
    Lighting.Brightness = 2

    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") or v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") then
            table.insert(removedLightingChildren, v)
            v.Parent = nil
        end
    end

    if Terrain then
        Terrain.WaterWaveSize = 0
        Terrain.WaterWaveSpeed = 0
        Terrain.WaterTransparency = 1
        Terrain.WaterReflectance = 0
        pcall(function()
            sethiddenproperty(Terrain, "Decoration", false)
        end)
    end

    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            originalPartsData[v] = {Material = v.Material, Color = v.Color, Reflectance = v.Reflectance, CastShadow = v.CastShadow}
            v.Material = Enum.Material.SmoothPlastic
            v.Color = Color3.fromRGB(128, 128, 128)
            v.Reflectance = 0
            v.CastShadow = false
        elseif v:IsA("Decal") or v:IsA("Texture") or v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("Beam") then
            v:Destroy()
        end
    end
end

local function revertOptimization()
    Lighting.GlobalShadows = originalLightingProps.GlobalShadows
    Lighting.FogEnd = originalLightingProps.FogEnd
    Lighting.FogStart = originalLightingProps.FogStart
    Lighting.Brightness = originalLightingProps.Brightness

    for _, v in ipairs(removedLightingChildren) do
        if v and v.Parent == nil then
            v.Parent = Lighting
        end
    end
    removedLightingChildren = {}

    for part, data in pairs(originalPartsData) do
        if part and part.Parent then
            part.Material = data.Material
            part.Color = data.Color
            part.Reflectance = data.Reflectance
            part.CastShadow = data.CastShadow
        end
    end
    originalPartsData = {}

    for _, conn in ipairs(connections) do
        if conn then conn:Disconnect() end
    end
    connections = {}
end

local function optimizeCharacter(character)
    task.spawn(function()
        for _, v in ipairs(character:GetChildren()) do
            if v:IsA("Accessory") or v:IsA("Clothing") or v:IsA("ShirtGraphic") or v:IsA("Pants") or v:IsA("Shirt") then
                v:Destroy()
            elseif v:IsA("BasePart") then
                v.Material = Enum.Material.SmoothPlastic
                v.Color = Color3.fromRGB(128, 128, 128)
                v.Reflectance = 0
                v.CastShadow = false
            end
        end

        local humanoid = character:WaitForChild("Humanoid", 5)
        if humanoid then
            local animator = humanoid:FindFirstChildOfClass("Animator")
            if animator then
                for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                    track:Stop(0)
                end
                animator.AnimationPlayed:Connect(function(track)
                    if currentMode == "ULTRA" then
                        track:Stop(0)
                    end
                end)
            end
        end
    end)
end

ToggleModeBtn.MouseButton1Click:Connect(function()
    if currentMode == "OFF" then
        currentMode = "LITE"
        ToggleModeBtn.Text = "Fix Lag: LITE"
        ToggleModeBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
        ToggleModeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        ModeStroke.Color = Color3.fromRGB(100, 100, 100)
        ModeLabel.Text = "Mode: Lite Optimization"
        
        applyLiteOptimization()
        
    elseif currentMode == "LITE" then
        currentMode = "ULTRA"
        ToggleModeBtn.Text = "Fix Lag: ULTRA"
        ToggleModeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        ToggleModeBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
        ModeStroke.Color = Color3.fromRGB(150, 150, 150)
        ModeLabel.Text = "Mode: Ultra Optimization"
        
        revertOptimization()
        applyUltraOptimization()
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                optimizeCharacter(player.Character)
            end
        end

        table.insert(connections, Players.PlayerAdded:Connect(function(player)
            table.insert(connections, player.CharacterAdded:Connect(function(char)
                if currentMode == "ULTRA" then
                    optimizeCharacter(char)
                end
            end))
        end))

        for _, player in ipairs(Players:GetPlayers()) do
            table.insert(connections, player.CharacterAdded:Connect(function(char)
                if currentMode == "ULTRA" then
                    optimizeCharacter(char)
                end
            end))
        end

        table.insert(connections, workspace.DescendantAdded:Connect(function(v)
            if currentMode ~= "ULTRA" then return end
            task.spawn(function()
                if v:IsA("BasePart") then
                    originalPartsData[v] = {Material = v.Material, Color = v.Color, Reflectance = v.Reflectance, CastShadow = v.CastShadow}
                    v.Material = Enum.Material.SmoothPlastic
                    v.Color = Color3.fromRGB(128, 128, 128)
                    v.Reflectance = 0
                    v.CastShadow = false
                elseif v:IsA("Decal") or v:IsA("Texture") or v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Beam") then
                    v:Destroy()
                elseif v:IsA("Accessory") or v:IsA("Clothing") then
                    v:Destroy()
                end
            end)
        end))
        
    else
        currentMode = "OFF"
        ToggleModeBtn.Text = "Fix Lag: OFF"
        ToggleModeBtn.TextColor3 = Color3.fromRGB(170, 170, 170)
        ToggleModeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        ModeStroke.Color = Color3.fromRGB(60, 60, 60)
        ModeLabel.Text = "Mode: None"
        
        revertOptimization()
    end
end)

ToggleBlackBtn.MouseButton1Click:Connect(function()
    isBlackScreenActive = not isBlackScreenActive
    if isBlackScreenActive then
        ToggleBlackBtn.Text = "Black Screen: ON"
        ToggleBlackBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        ToggleBlackBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
        BlackStroke.Color = Color3.fromRGB(130, 130, 130)
        BlackScreenFrame.Visible = true
    else
        ToggleBlackBtn.Text = "Black Screen: OFF"
        ToggleBlackBtn.TextColor3 = Color3.fromRGB(170, 170, 170)
        ToggleBlackBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        BlackStroke.Color = Color3.fromRGB(60, 60, 60)
        BlackScreenFrame.Visible = false
    end
end)

ToggleStatsBtn.MouseButton1Click:Connect(function()
    isStatsVisible = not isStatsVisible
    StatsFrame.Visible = isStatsVisible
    if isStatsVisible then
        ToggleStatsBtn.Text = "Stat Info: ON"
        ToggleStatsBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
        ToggleStatsBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
        StatsToggleStroke.Color = Color3.fromRGB(80, 80, 80)
    else
        ToggleStatsBtn.Text = "Stat Info: OFF"
        ToggleStatsBtn.TextColor3 = Color3.fromRGB(170, 170, 170)
        ToggleStatsBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        StatsToggleStroke.Color = Color3.fromRGB(60, 60, 60)
    end
end)

ToggleGuiBtn.MouseButton1Click:Connect(function()
    isGuiVisible = not isGuiVisible
    MainFrame.Visible = isGuiVisible
    if isGuiVisible then
        ToggleGuiBtn.Text = "UI"
        ToggleGuiBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    else
        ToggleGuiBtn.Text = "Show"
        ToggleGuiBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    end
end)
