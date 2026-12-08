-- Syrphix Universal | BloxStrike (Safe Hook Fix)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ============ CONFIG ============
local Config = {
    Player = { WalkSpeed = 16, JumpPower = 50 },
    ESP = {
        Enabled = true, Boxes = true, Skeletons = true, Tracers = false,
        BoxColor = Color3.fromRGB(255, 60, 60), SkeletonColor = Color3.fromRGB(255, 255, 255), TracerColor = Color3.fromRGB(255, 255, 255),
        BoxThickness = 1, MaxDistance = 2000,
    },
    Aimbot = { Enabled = false, Smoothing = 0.15, FOV = 120, Keybind = Enum.KeyCode.Q, TargetPart = "Head" },
    SilentAim = { Enabled = false, FOV = 150, Keybind = Enum.KeyCode.E },
    FOVCircle = { Show = true, Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Radius = 120 },
}

-- ============ IS ENEMY ============
local function isEnemy(player)
    if player == LocalPlayer then return false end
    if not LocalPlayer.Team or not player.Team then return true end
    return LocalPlayer.TeamColor ~= player.TeamColor
end

-- ============ BLUR ============
local blur = Instance.new("BlurEffect")
blur.Size = 0
blur.Parent = Lighting

-- ============ DRAWING ESP ============
local FOVCircle = Drawing.new("Circle")
FOVCircle.Filled = false; FOVCircle.Transparency = 1; FOVCircle.Visible = false

local ESPData = {}

local function createBox()
    local lines = {}
    for i = 1, 4 do
        local l = Drawing.new("Line")
        l.Transparency = 1; l.Visible = false; table.insert(lines, l)
    end
    return lines
end

local function createSkeleton()
    local lines = {}
    local conns = {
        {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
        {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
        {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
        {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
        {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
    }
    for i = 1, #conns do
        local l = Drawing.new("Line")
        l.Transparency = 1; l.Visible = false
        lines[i] = {line = l, from = conns[i][1], to = conns[i][2]}
    end
    return lines
end

local function removeESP(player)
    local data = ESPData[player]
    if not data then return end
    if data.box then for _, l in ipairs(data.box) do l:Remove() end end
    if data.skeleton then for _, e in ipairs(data.skeleton) do e.line:Remove() end end
    if data.tracer then data.tracer:Remove() end
    ESPData[player] = nil
end

local function initESP(player)
    if player == LocalPlayer then return end
    if ESPData[player] then removeESP(player) end
    ESPData[player] = { box = createBox(), skeleton = createSkeleton(), tracer = Drawing.new("Line") }
    ESPData[player].tracer.Transparency = 1; ESPData[player].tracer.Visible = false
end

local function updateESP()
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    for player, data in pairs(ESPData) do
        if not Config.ESP.Enabled or not isEnemy(player) then
            for _, l in ipairs(data.box) do l.Visible = false end
            for _, e in ipairs(data.skeleton) do e.line.Visible = false end
            data.tracer.Visible = false; continue
        end

        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        local humanoid = char and char:FindFirstChild("Humanoid")

        if not (hrp and head and humanoid and humanoid.Health > 0) then
            for _, l in ipairs(data.box) do l.Visible = false end
            for _, e in ipairs(data.skeleton) do e.line.Visible = false end
            data.tracer.Visible = false; continue
        end

        local dist = (hrp.Position - myRoot.Position).Magnitude
        if dist > Config.ESP.MaxDistance then
            for _, l in ipairs(data.box) do l.Visible = false end
            for _, e in ipairs(data.skeleton) do e.line.Visible = false end
            data.tracer.Visible = false; continue
        end

        if Config.ESP.Boxes then
            local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
            local bottom = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
            local left = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(1.5, 0, 0))
            local right = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(1.5, 0, 0))
            if top.Z > 0 and bottom.Z > 0 and left.Z > 0 and right.Z > 0 then
                local w = math.abs(right.X - left.X); local h = math.abs(bottom.Y - top.Y)
                local x = math.min(left.X, right.X); local y = top.Y
                local c = {Vector2.new(x, y), Vector2.new(x+w, y), Vector2.new(x+w, y+h), Vector2.new(x, y+h)}
                for i=1,4 do
                    data.box[i].Thickness = Config.ESP.BoxThickness
                    data.box[i].Color = Config.ESP.BoxColor
                end
                data.box[1].From = c[1]; data.box[1].To = c[2]; data.box[1].Visible = true
                data.box[2].From = c[2]; data.box[2].To = c[3]; data.box[2].Visible = true
                data.box[3].From = c[3]; data.box[3].To = c[4]; data.box[3].Visible = true
                data.box[4].From = c[4]; data.box[4].To = c[1]; data.box[4].Visible = true
            else
                for _, l in ipairs(data.box) do l.Visible = false end
            end
        else
            for _, l in ipairs(data.box) do l.Visible = false end
        end

        if Config.ESP.Skeletons then
            for _, e in ipairs(data.skeleton) do
                local p1 = char:FindFirstChild(e.from); local p2 = char:FindFirstChild(e.to)
                if p1 and p2 then
                    local s1 = Camera:WorldToViewportPoint(p1.Position); local s2 = Camera:WorldToViewportPoint(p2.Position)
                    if s1.Z > 0 and s2.Z > 0 then
                        e.line.From = Vector2.new(s1.X, s1.Y); e.line.To = Vector2.new(s2.X, s2.Y)
                        e.line.Thickness = 1; e.line.Color = Config.ESP.SkeletonColor; e.line.Visible = true
                    else e.line.Visible = false end
                else e.line.Visible = false end
            end
        else
            for _, e in ipairs(data.skeleton) do e.line.Visible = false end
        end

        if Config.ESP.Tracers then
            local s = Camera:WorldToViewportPoint(hrp.Position)
            if s.Z > 0 then
                data.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                data.tracer.To = Vector2.new(s.X, s.Y)
                data.tracer.Color = Config.ESP.TracerColor; data.tracer.Thickness = 1; data.tracer.Visible = true
            else data.tracer.Visible = false end
        else data.tracer.Visible = false end
    end
end

-- ============ AIMBOT ============
local aimbotActive = false
local silentAimActive = false

local function getTargets(fov, partName)
    local targets = {}; local center = Camera.ViewportSize / 2
    for _, player in ipairs(Players:GetPlayers()) do
        if isEnemy(player) then
            local char = player.Character
            if char then
                local part = char:FindFirstChild(partName); local hum = char:FindFirstChild("Humanoid")
                if part and hum and hum.Health > 0 then
                    local sp, on = Camera:WorldToViewportPoint(part.Position)
                    if on and sp.Z > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d <= fov then table.insert(targets, {part = part, dist = d}) end
                    end
                end
            end
        end
    end
    table.sort(targets, function(a, b) return a.dist < b.dist end)
    return targets
end

local function doAimbot()
    if not Config.Aimbot.Enabled or not aimbotActive then return end
    local tg = getTargets(Config.Aimbot.FOV, "Head")
    if #tg > 0 then
        local goal = CFrame.lookAt(Camera.CFrame.Position, tg[1].part.Position)
        Camera.CFrame = Camera.CFrame:Lerp(goal, Config.Aimbot.Smoothing)
    end
end

-- Safe Hook for Silent Aim
local hookEnabled = false
pcall(function()
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if not checkcaller() and Config.SilentAim.Enabled and silentAimActive then
            if self == Mouse and (key == "Hit" or key == "Target") then
                local tg = getTargets(Config.SilentAim.FOV, "Head")
                if #tg > 0 then return key == "Hit" and CFrame.new(tg[1].part.Position) or tg[1].part end
            end
        end
        return oldIndex(self, key)
    end)
    hookEnabled = true
end)

-- ============ UI CREATION ============
local function createUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "SyrphixUI"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
    
    -- Fallback for CoreGui
    local success = pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not success then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    -- Floating S Button
    local floatBtn = Instance.new("TextButton")
    floatBtn.Size = UDim2.new(0, 45, 0, 45)
    floatBtn.Position = UDim2.new(0, 20, 0, 100)
    floatBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    floatBtn.Text = "S"
    floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    floatBtn.Font = Enum.Font.GothamBold
    floatBtn.TextSize = 24
    floatBtn.Parent = gui
    Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

    -- Main Frame
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 500, 0, 350)
    main.Position = UDim2.new(0.5, -250, 0.5, -175)
    main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    main.BorderSizePixel = 0
    main.Visible = false
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

    -- Top Bar
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 30)
    topBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    topBar.Parent = main
    Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 8)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = "Syrphix | BloxStrike"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.Parent = topBar
    title.Position = UDim2.new(0, 10, 0, 0)

    -- Close Button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -30, 0, 0)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    closeBtn.Parent = topBar
    closeBtn.MouseButton1Click:Connect(function()
        main.Visible = false
        blur.Size = 0
    end)

    -- Tabs Container
    local tabsFrame = Instance.new("Frame")
    tabsFrame.Size = UDim2.new(0, 100, 1, -30)
    tabsFrame.Position = UDim2.new(0, 0, 0, 30)
    tabsFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    tabsFrame.Parent = main

    local pages = {}

    local function createPage(name)
        local frame = Instance.new("ScrollingFrame")
        frame.Size = UDim2.new(1, -100, 1, -30)
        frame.Position = UDim2.new(0, 100, 0, 30)
        frame.BackgroundTransparency = 1; frame.BorderSizePixel = 0
        frame.ScrollBarThickness = 2; frame.Parent = main; frame.Visible = false
        pages[name] = frame
        return frame
    end

    local function createTabBtn(name, text)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 40)
        btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
        btn.Text = text; btn.TextColor3 = Color3.fromRGB(150, 150, 150)
        btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 13
        btn.BorderSizePixel = 0; btn.Parent = tabsFrame

        btn.MouseButton1Click:Connect(function()
            for _, p in pairs(pages) do p.Visible = false end
            for _, b in pairs(tabsFrame:GetChildren()) do
                if b:IsA("TextButton") then b.BackgroundColor3 = Color3.fromRGB(25, 25, 25); b.TextColor3 = Color3.fromRGB(150, 150, 150) end
            end
            btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            pages[name].Visible = true
        end)
        return btn
    end

    local pPlayer = createPage("Player")
    local pESP = createPage("ESP")
    local pCombat = createPage("Combat")

    createTabBtn("Player", "Player").Position = UDim2.new(0, 0, 0, 0)
    createTabBtn("ESP", "ESP").Position = UDim2.new(0, 0, 0, 40)
    createTabBtn("Combat", "Combat").Position = UDim2.new(0, 0, 0, 80)

    tabsFrame:GetChildren()[1].BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    tabsFrame:GetChildren()[1].TextColor3 = Color3.fromRGB(255, 255, 255)
    pPlayer.Visible = true

    -- Movable S Button Logic
    local btnDragging = false
    local btnDragStart, btnStartPos
    local isDragging = false

    floatBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            btnDragging = true; isDragging = false; btnDragStart = input.Position; btnStartPos = floatBtn.Position
        end
    end)

    floatBtn.InputChanged:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and btnDragging then
            local delta = input.Position - btnDragStart
            if delta.Magnitude > 5 then isDragging = true end
            if isDragging then
                floatBtn.Position = UDim2.new(btnStartPos.X.Scale, btnStartPos.X.Offset + delta.X, btnStartPos.Y.Scale, btnStartPos.Y.Offset + delta.Y)
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            if btnDragging then
                btnDragging = false
                if not isDragging then
                    main.Visible = not main.Visible
                    blur.Size = main.Visible and 24 or 0
                    if main.Visible then main.Position = UDim2.new(0.5, -250, 0.5, -175) end
                end
            end
        end
    end)

    -- Helpers
    local function createToggle(parent, text, initial, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 30); frame.BackgroundTransparency = 1; frame.Parent = parent
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -60, 1, 0); label.BackgroundTransparency = 1; label.Text = text
        label.TextColor3 = Color3.fromRGB(200, 200, 200); label.Font = Enum.Font.Gotham; label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left; label.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 40, 0, 20); btn.Position = UDim2.new(1, -40, 0, 5)
        btn.BackgroundColor3 = initial and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(50, 50, 50)
        btn.Text = ""; btn.Parent = frame
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 16, 0, 16)
        knob.Position = initial and UDim2.new(0, 22, 0, 2) or UDim2.new(0, 2, 0, 2)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255); knob.Parent = btn
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
        Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

        local state = initial
        btn.MouseButton1Click:Connect(function()
            state = not state
            btn.BackgroundColor3 = state and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(50, 50, 50)
            knob.Position = state and UDim2.new(0, 22, 0, 2) or UDim2.new(0, 2, 0, 2)
            callback(state)
        end)
        return frame
    end

    local function createSlider(parent, text, min, max, initial, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 40); frame.BackgroundTransparency = 1; frame.Parent = parent
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -50, 0, 15); label.BackgroundTransparency = 1; label.Text = text .. ": " .. initial
        label.TextColor3 = Color3.fromRGB(200, 200, 200); label.Font = Enum.Font.Gotham; label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left; label.Parent = frame

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, -50, 0, 4); bar.Position = UDim2.new(0, 0, 0, 25)
        bar.BackgroundColor3 = Color3.fromRGB(50, 50, 50); bar.Parent = frame
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((initial - min) / (max - min), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 120, 255); fill.Parent = bar
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""; btn.Parent = bar

        local dragging = false
        btn.MouseButton1Down:Connect(function() dragging = true end)
        UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local relative = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local val = math.floor(min + (max - min) * relative)
                fill.Size = UDim2.new(relative, 0, 1, 0)
                label.Text = text .. ": " .. val
                callback(val)
            end
        end)
        return frame
    end

    local function createKeybind(parent, text, initial, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 30); frame.BackgroundTransparency = 1; frame.Parent = parent
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -100, 1, 0); label.BackgroundTransparency = 1; label.Text = text
        label.TextColor3 = Color3.fromRGB(200, 200, 200); label.Font = Enum.Font.Gotham; label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left; label.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 80, 0, 22); btn.Position = UDim2.new(1, -80, 0, 4)
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40); btn.Text = initial.Name
        btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.Font = Enum.Font.Gotham; btn.TextSize = 12; btn.Parent = frame
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

        local listening = false
        btn.MouseButton1Click:Connect(function()
            listening = true; btn.Text = "..."
        end)

        local conn
        conn = UserInputService.InputBegan:Connect(function(input, proc)
            if listening and not proc and input.UserInputType == Enum.UserInputType.Keyboard then
                listening = false; btn.Text = input.KeyCode.Name; callback(input.KeyCode); conn:Disconnect()
            end
        end)
        return frame
    end

    -- Page Content
    createSlider(pPlayer, "WalkSpeed", 16, 200, 16, function(v)
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = v
        end
    end)
    createSlider(pPlayer, "JumpPower", 50, 200, 50, function(v)
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = v; LocalPlayer.Character.Humanoid.UseJumpPower = true
        end
    end)

    local espLayout = Instance.new("UIListLayout", pESP)
    espLayout.SortOrder = Enum.SortOrder.LayoutOrder; espLayout.Padding = UDim.new(0, 5)
    createToggle(pESP, "ESP Master", Config.ESP.Enabled, function(v) Config.ESP.Enabled = v end)
    createToggle(pESP, "Boxes", Config.ESP.Boxes, function(v) Config.ESP.Boxes = v end)
    createToggle(pESP, "Skeletons", Config.ESP.Skeletons, function(v) Config.ESP.Skeletons = v end)
    createToggle(pESP, "Tracers", Config.ESP.Tracers, function(v) Config.ESP.Tracers = v end)
    createSlider(pESP, "Max Distance", 100, 5000, 2000, function(v) Config.ESP.MaxDistance = v end)
    createSlider(pESP, "Box Thickness", 1, 5, 1, function(v) Config.ESP.BoxThickness = v end)
    createToggle(pESP, "Show FOV", Config.FOVCircle.Show, function(v) Config.FOVCircle.Show = v end)
    createSlider(pESP, "FOV Radius", 50, 400, 120, function(v) Config.FOVCircle.Radius = v end)

    local combatLayout = Instance.new("UIListLayout", pCombat)
    combatLayout.SortOrder = Enum.SortOrder.LayoutOrder; combatLayout.Padding = UDim.new(0, 5)
    createToggle(pCombat, "Aimbot Enabled", Config.Aimbot.Enabled, function(v) Config.Aimbot.Enabled = v end)
    createSlider(pCombat, "Aimbot FOV", 20, 300, 120, function(v) Config.Aimbot.FOV = v end)
    createSlider(pCombat, "Aimbot Smoothing", 1, 100, 15, function(v) Config.Aimbot.Smoothing = v / 100 end)
    createKeybind(pCombat, "Aimbot Key", Config.Aimbot.Keybind, function(k) Config.Aimbot.Keybind = k end)

    createToggle(pCombat, "Silent Aim", Config.SilentAim.Enabled, function(v) Config.SilentAim.Enabled = v end)
    createSlider(pCombat, "Silent FOV", 20, 300, 150, function(v) Config.SilentAim.FOV = v end)
    createKeybind(pCombat, "Silent Key", Config.SilentAim.Keybind, function(k) Config.SilentAim.Keybind = k end)

    -- Main Window Drag
    local dragging = false; local dragInput, dragStart, startPos
    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = main.Position
        end
    end)
    topBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

createUI()

-- ============ MAIN LOOP ============
RunService.RenderStepped:Connect(function()
    updateESP()
    doAimbot()
    FOVCircle.Radius = Config.FOVCircle.Radius
    FOVCircle.Color = Config.FOVCircle.Color
    FOVCircle.Position = Camera.ViewportSize / 2
    FOVCircle.Visible = Config.FOVCircle.Show and Config.ESP.Enabled
end)

-- ============ INPUT ============
UserInputService.InputBegan:Connect(function(input, proc)
    if proc then return end
    if input.KeyCode == Config.Aimbot.Keybind then aimbotActive = true end
    if input.KeyCode == Config.SilentAim.Keybind then silentAimActive = not silentAimActive end
end)

UserInputService.InputEnded:Connect(function(input, proc)
    if proc then return end
    if input.KeyCode == Config.Aimbot.Keybind then aimbotActive = false end
end)

-- ============ PLAYER LIFECYCLE ============
for _, p in ipairs(Players:GetPlayers()) do
    initESP(p)
    p.CharacterAdded:Connect(function() task.wait(0.5); initESP(p) end)
end
Players.PlayerAdded:Connect(function(p)
    initESP(p)
    p.CharacterAdded:Connect(function() task.wait(0.5); initESP(p) end)
end)
Players.PlayerRemoving:Connect(removeESP)

print("[Syrphix] Loaded. Hook safe.")