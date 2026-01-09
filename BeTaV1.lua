--[[
    --------------------------------------------------------
    TRIAL V4 - FLUENT OPTIMIZED VERSION (FIXED TOGGLE)
    Build: Complete Edition
    Author: Integrated by Han khac (Based on User Request)
    Framework: Fluent UI Library
    --------------------------------------------------------
]]

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local Window = Fluent:CreateWindow({
    Title = "Trial V4 Script " .. Fluent.Version,
    SubTitle = "by Han Khac",
    TabWidth = 160,
    Size = UDim2.fromOffset(460, 320),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tabs = {
    Main = Window:AddTab({ Title = "Auto Attack", Icon = "sword" }),
    Race = Window:AddTab({ Title = "Trial V4", Icon = "timer" }),
    Teleport = Window:AddTab({ Title = "Teleport [Beta]", Icon = "map" }),
    Settings = Window:AddTab({ Title = "Settings / FPS", Icon = "settings" })
}

local Options = Fluent.Options

function Tween(targetCFrame, speed)
    if not speed then speed = 300 end -- Default Speed
    local Distance = (LocalPlayer.Character.HumanoidRootPart.Position - targetCFrame.Position).Magnitude
    local Time = Distance / speed
    
    local tweenInfo = TweenInfo.new(Time, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(LocalPlayer.Character.HumanoidRootPart, tweenInfo, {CFrame = targetCFrame})
    tween:Play()
end

function Tween2(targetCFrame)
    Tween(targetCFrame, 350)
end

function EquipTool(toolName)
    local backpack = LocalPlayer.Backpack
    local character = LocalPlayer.Character
    if character and backpack then
        local tool = backpack:FindFirstChild(toolName)
        if tool then
            character.Humanoid:EquipTool(tool)
        end
    end
end

do
    local function OptimizeGraphics()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") then
                v.Enabled = false
            end
        end
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("MeshPart") then
                v.Material = Enum.Material.SmoothPlastic
                v.Reflectance = 0
                v.CastShadow = false
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v:Destroy()
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") then
                v.Enabled = false
            end
        end
        Fluent:Notify({Title = "System", Content = "Đã tối ưu hóa đồ họa (FPS Boost)", Duration = 3})
    end

    Tabs.Settings:AddButton({
        Title = "Fix Lag / Boost FPS",
        Description = "Xóa hiệu ứng, làm mượt game",
        Callback = OptimizeGraphics
    })

    -- FPS Overlay Toggle
    local OverlayToggle = Tabs.Settings:AddToggle("FPSOverlay", {Title = "Hiện FPS/Ping Overlay", Default = true})
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "HanKhacStats"
    ScreenGui.Parent = CoreGui
    ScreenGui.Enabled = true
    
    local MainFrame = Instance.new("Frame")
    MainFrame.Parent = ScreenGui
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    MainFrame.BackgroundTransparency = 0.3
    MainFrame.Position = UDim2.new(0, 10, 0, 10)
    MainFrame.Size = UDim2.new(0, 220, 0, 40)
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
    
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Parent = MainFrame
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Size = UDim2.new(1,0,1,0)
    StatusLabel.Font = Enum.Font.GothamBold
    StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 127)
    StatusLabel.TextSize = 14
    
    local UIStroke = Instance.new("UIStroke")
    UIStroke.Parent = MainFrame
    UIStroke.Color = Color3.fromRGB(0, 255, 127)
    UIStroke.Thickness = 1.5
    
    spawn(function()
        while true do
            if ScreenGui and StatusLabel then
                local fps = math.floor(1 / RunService.RenderStepped:Wait())
                local ping = 0
                pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValueString():split(" ")[1]) end)
                StatusLabel.Text = string.format("FPS: %d | Ping: %d ms\n- By Hàn khắc -", fps, ping)
            end
            wait(0.5)
        end
    end)
    
    OverlayToggle:OnChanged(function(Value)
        ScreenGui.Enabled = Value
    end)
end

    _G.CloudConfig = {
        Enabled = false,
        AttackSpeed = 12,
        Range = 85,
        DisableRendering = false
    }

    local AttackToggle = Tabs.Main:AddToggle("AutoAttack", {Title = "Auto Attack (Cloud V8)", Default = false})
    AttackToggle:OnChanged(function(Value)
        _G.CloudConfig.Enabled = Value
    end)

    Tabs.Main:AddSlider("AttackSpeed", {
        Title = "Attack Speed",
        Description = "Tốc độ đánh (10-15 an toàn)",
        Default = 12,
        Min = 1,
        Max = 20,
        Rounding = 0,
        Callback = function(Value)
            _G.CloudConfig.AttackSpeed = Value
        end
    })

    task.spawn(function()
        local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
        local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
        local RegisterHit = Net:WaitForChild("RE/RegisterHit")
        
        while true do
            local dt = RunService.Stepped:Wait()
            if _G.CloudConfig.Enabled then
                local Character = LocalPlayer.Character
                if Character and Character:FindFirstChildOfClass("Tool") then
                    local Tool = Character:FindFirstChildOfClass("Tool")
                    if Tool.ToolTip ~= "Gun" then
                        local Targets = {}
                        local MyPos = Character.HumanoidRootPart.Position
                        local Enemies = workspace:FindFirstChild("Enemies")
                        if Enemies then
                            for _, v in pairs(Enemies:GetChildren()) do
                                if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 and v:FindFirstChild("HumanoidRootPart") then
                                    if (v.HumanoidRootPart.Position - MyPos).Magnitude <= _G.CloudConfig.Range then
                                        table.insert(Targets, {v, v.HumanoidRootPart})
                                        if #Targets >= 5 then break end
                                    end
                                end
                            end
                        end
                        
                        if #Targets > 0 then
                            for i = 1, _G.CloudConfig.AttackSpeed do
                                RegisterAttack:FireServer(0)
                                RegisterHit:FireServer(Targets[1][2], Targets)
                            end
                        end
                    end
                end
            end
        end
    end)
end

    local Section = Tabs.Race:AddSection("Race Upgrades")

    Tabs.Race:AddButton({
        Title = "Buy Gear",
        Callback = function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(28286.35, 14895.3, 102.62))
            Tween2(CFrame.new(28981.55, 14888.4, -120.24))
        end
    })

    Tabs.Race:AddButton({
        Title = "Pull Lever",
        Callback = function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(28286.35, 14895.3, 102.62))
            Tween2(CFrame.new(28575.18, 14936.6, 72.31))
        end
    })

    Tabs.Race:AddButton({
        Title = "Teleport Door Race",
        Callback = function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(28286.35, 14895.3, 102.62))
            local race = LocalPlayer.Data.Race.Value
            if race == "Human" then Tween2(CFrame.new(29221.8, 14890.9, -205.9))
            elseif race == "Skypiea" then Tween2(CFrame.new(28960.1, 14919.6, 235.0))
            elseif race == "Fishman" then Tween2(CFrame.new(28231.1, 14890.9, -211.6))
            elseif race == "Cyborg" then Tween2(CFrame.new(28502.6, 14895.9, -423.7))
            elseif race == "Ghoul" then Tween2(CFrame.new(28674.2, 14890.6, 445.4))
            elseif race == "Mink" then Tween2(CFrame.new(29012.3, 14890.9, -380.1))
            end
        end
    })

    local SectionTrial = Tabs.Race:AddSection("Auto Trial Logic")

    local AutoTrialToggle = Tabs.Race:AddToggle("AutoTrial", {Title = "Auto Complete Trial", Default = false})
    _G.AutoQuestRace = false

    AutoTrialToggle:OnChanged(function(Value)
        _G.AutoQuestRace = Value
    end)

    spawn(function()
        while wait(0.5) do
            if _G.AutoQuestRace then
                pcall(function()
                    local race = LocalPlayer.Data.Race.Value
                    
                    if race == "Human" then
                        for i,v in pairs(game.Workspace.Enemies:GetDescendants()) do
                            if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 and v:FindFirstChild("HumanoidRootPart") then
                                v.Humanoid.Health = 0 
                                v.HumanoidRootPart.CanCollide = false
                                sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
                            end
                        end
                        
                    elseif race == "Skypiea" then
                        for i,v in pairs(game:GetService("Workspace").Map.SkyTrial.Model:GetDescendants()) do
                            if v.Name == "snowisland_Cylinder.081" then
                                LocalPlayer.Character.HumanoidRootPart.CFrame = v.CFrame * CFrame.new(0,5,0)
                            end
                        end
                        
                    elseif race == "Fishman" then
                        local sb = game:GetService("Workspace").SeaBeasts:FindFirstChild("SeaBeast1")
                        if sb and sb:FindFirstChild("HumanoidRootPart") then
                            local target = sb.HumanoidRootPart
                            Tween(target.CFrame * CFrame.new(0,10,0))
                            VirtualInputManager:SendKeyEvent(true, "Z", false, game)
                            wait(0.1)
                            VirtualInputManager:SendKeyEvent(true, "X", false, game)
                            wait(0.1)
                            VirtualInputManager:SendKeyEvent(true, "C", false, game)
                        end
                        
                    elseif race == "Cyborg" then
                         Tween(CFrame.new(28654, 14898.7, -30))
                         
                    elseif race == "Ghoul" then
                        for i,v in pairs(game.Workspace.Enemies:GetDescendants()) do
                            if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                                v.Humanoid.Health = 0
                            end
                        end
                        
                    elseif race == "Mink" then
                         for i,v in pairs(game:GetService("Workspace"):GetDescendants()) do
                            if v.Name == "StartPoint" then
                                Tween(v.CFrame * CFrame.new(0,10,0))
                            end
                         end
                    end
                end)
            end
        end
    end)

    local KillTrialToggle = Tabs.Race:AddToggle("KillPlayer", {Title = "Kill Player Complete Trial", Default = false})
    _G.AutoKillTrial = false
    KillTrialToggle:OnChanged(function(Value)
        _G.AutoKillTrial = Value
    end)

    spawn(function()
        while wait(0.5) do
            if _G.AutoKillTrial then
                pcall(function()
                    for _, v in pairs(Players:GetChildren()) do
                        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                            local dist = (v.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                            if dist <= 300 and v.Character.Humanoid.Health > 0 then
                                Tween(v.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,3))
                                VirtualInputManager:SendMouseButtonEvent(0,0, 0, true, game, 1)
                                VirtualInputManager:SendMouseButtonEvent(0,0, 0, false, game, 1)
                            end
                        end
                    end
                end)
            end
        end
    end)
end

    Tabs.Teleport:AddButton({
        Title = "Reset Teleport to Great Tree",
        Description = "Reset nhân vật & bay đến Great Tree",
        Callback = function()
            Tween(CFrame.new(28286.35, 14895.3, 102.62), 300)
        end
    })

    Tabs.Teleport:AddButton({
        Title = "Teleport Top & Talk NPC",
        Description = "Bay lên đỉnh cây & Nói chuyện",
        Callback = function()
            Tween(CFrame.new(28654, 14950, 0), 300) 
            wait(1)
            ReplicatedStorage.Remotes.CommF_:InvokeServer("StartTrial")
            Fluent:Notify({Title = "Beta", Content = "Đã thử kích hoạt NPC Trial", Duration = 3})
        end
    })
end

    if CoreGui:FindFirstChild("HanKhacToggle") then
        CoreGui.HanKhacToggle:Destroy()
    end

    local ToggleGui = Instance.new("ScreenGui")
    ToggleGui.Name = "HanKhacToggle"
    ToggleGui.Parent = CoreGui
    ToggleGui.ResetOnSpawn = false -- Giữ nút khi chết
    
    local ToggleBtn = Instance.new("ImageButton")
    ToggleBtn.Parent = ToggleGui
    ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
    ToggleBtn.Position = UDim2.new(0, 50, 0.4, 0)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    ToggleBtn.BorderColor3 = Color3.fromRGB(0, 255, 127)
    ToggleBtn.BorderSizePixel = 2
    
    local userId = LocalPlayer.UserId
    local thumbType = Enum.ThumbnailType.HeadShot
    local thumbSize = Enum.ThumbnailSize.Size420x420
    local content, isReady = Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)
    ToggleBtn.Image = content

    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 100) -- Bo tròn hoàn toàn
    UICorner.Parent = ToggleBtn

    local StateLabel = Instance.new("TextLabel")
    StateLabel.Parent = ToggleBtn
    StateLabel.Size = UDim2.new(1, 0, 0.35, 0) -- Chiều cao vừa đủ
    StateLabel.Position = UDim2.new(0, 0, 0.8, 0) -- Nằm dưới nút một chút hoặc đè lên dưới
    StateLabel.AnchorPoint = Vector2.new(0, 0.5) -- Căn chỉnh
    StateLabel.Position = UDim2.new(0, 0, 0.8, 0)
    StateLabel.BackgroundColor3 = Color3.new(0,0,0) -- Nền Đen
    StateLabel.BackgroundTransparency = 0 -- Không trong suốt
    StateLabel.TextColor3 = Color3.new(1,1,1) -- Chữ Trắng
    StateLabel.Text = "ON"
    StateLabel.Font = Enum.Font.GothamBold
    StateLabel.TextSize = 11
    StateLabel.BorderSizePixel = 0
    
    local LabelCorner = Instance.new("UICorner")
    LabelCorner.CornerRadius = UDim.new(0, 4)
    LabelCorner.Parent = StateLabel

    local dragging = false
    local dragInput, dragStart, startPos
    local hasMoved = false -- Biến kiểm tra xem có di chuyển chuột không

    ToggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            hasMoved = false -- Reset trạng thái di chuyển
            dragStart = input.Position
            startPos = ToggleBtn.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    ToggleBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                local delta = input.Position - dragStart
                -- Chỉ di chuyển nếu kéo chuột đủ xa (tránh rung tay làm mất click)
                if delta.Magnitude > 2 then 
                    hasMoved = true
                    ToggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end
        end
    end)

    local UI_Visible = true
    ToggleBtn.MouseButton1Click:Connect(function()
        if not hasMoved then -- Nếu chưa di chuyển (tức là click dứt khoát)
            UI_Visible = not UI_Visible
            
            pcall(function()
                Window.Frame.Visible = UI_Visible
            end)
            
            if UI_Visible then
                StateLabel.Text = "ON"
                StateLabel.TextColor3 = Color3.new(0, 1, 0) -- Xanh lá cho ON (trên nền đen)
            else
                StateLabel.Text = "OFF"
                StateLabel.TextColor3 = Color3.new(1, 0, 0) -- Đỏ cho OFF (trên nền đen)
            end
        end
    end)
end

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
InterfaceManager:BuildInterfaceSection(Tabs.Settings)
Window:SelectTab(1)

Fluent:Notify({
    Title = "Hàn Khắc Script",
    Content = "Trial V4 Loaded. Toggle Button Fixed!",
    Duration = 5
})
