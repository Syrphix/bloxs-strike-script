-- Syrphix | BloxStrike (Full Fix)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ============ RAYFIELD UI (FIXED LOADER) ============
local Rayfield
local success, err = pcall(function()
    local source = game:HttpGet('https://raw.githubusercontent.com/shlexware/Rayfield/main/source')
    if #source < 100 then error("Empty source") end
    Rayfield = loadstring(source)()
end)

if not success or not Rayfield then
    success, err = pcall(function()
        Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
    end)
end

if not success or not Rayfield then
    warn("[Syrphix] Failed to load Rayfield. HTTP requests blocked.")
    return
end

local Window = Rayfield:CreateWindow({
    Name = "Syrphix | BloxStrike",
    LoadingTitle = "Syrphix",
    LoadingSubtitle = "BloxStrike",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

-- ============ CONFIG ============
local Config = {
    ESP = { Enabled = true, Boxes = true, Skeletons = true, Tracers = false, MaxDistance = 2000, BoxThickness = 1 },
    Aimbot = { Enabled = false, Smoothing = 0.15, FOV = 120, Keybind = Enum.KeyCode.Q, TargetPart = "Head" },
    SilentAim = { Enabled = false, FOV = 150, Keybind = Enum.KeyCode.E },
    FOVCircle = { Show = true, Radius = 120 },
}

-- ============ GET REAL PLAYERS ONLY ============
local function getEnemyPlayers()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if char and hum and hum.Health > 0 then
                if not LocalPlayer.Team or not p.Team or LocalPlayer.TeamColor ~= p.TeamColor then
                    table.insert(list, p)
                end
            end
        end
    end
    return list
end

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
        {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"},
        {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"},
        {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"},
        {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"},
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
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    for player, data in pairs(ESPData) do
        local char = player.Character
        local hum = char and char:FindFirstChild("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")

        local isEnemy = (player ~= LocalPlayer) 
            and (not LocalPlayer.Team or not player.Team or LocalPlayer.TeamColor ~= player.TeamColor)

        if not Config.ESP.Enabled or not isEnemy or not hum or hum.Health <= 0 or not hrp or not head then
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
                for i=1,4 do data.box[i].Thickness = Config.ESP.BoxThickness; data.box[i].Color = Color3.fromRGB(255, 60, 60) end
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
                        e.line.Thickness = 1; e.line.Color = Color3.fromRGB(255, 255, 255); e.line.Visible = true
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
                data.tracer.Color = Color3.fromRGB(255, 255, 255); data.tracer.Thickness = 1; data.tracer.Visible = true
            else data.tracer.Visible = false end
        else data.tracer.Visible = false end
    end
end

-- ============ AIMBOT & SILENT ============
local aimbotActive = false
local silentAimActive = false

local function getTargets(fov)
    local targets = {}; local center = Camera.ViewportSize / 2
    local partName = Config.Aimbot.TargetPart
    
    for _, player in ipairs(getEnemyPlayers()) do
        local char = player.Character
        local part = char and char:FindFirstChild(partName)
        if part then
            local sp, on = Camera:WorldToViewportPoint(part.Position)
            if on and sp.Z > 0 then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d <= fov then table.insert(targets, {part = part, dist = d}) end
            end
        end
    end
    table.sort(targets, function(a, b) return a.dist < b.dist end)
    return targets
end

local function doAimbot()
    if not Config.Aimbot.Enabled or not aimbotActive then return end
    local tg = getTargets(Config.Aimbot.FOV)
    if #tg > 0 then
        local goal = CFrame.lookAt(Camera.CFrame.Position, tg[1].part.Position)
        Camera.CFrame = Camera.CFrame:Lerp(goal, Config.Aimbot.Smoothing)
    end
end

pcall(function()
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if not checkcaller() and Config.SilentAim.Enabled and silentAimActive then
            if self == Mouse and (key == "Hit" or key == "Target") then
                local tg = getTargets(Config.SilentAim.FOV)
                if #tg > 0 then return key == "Hit" and CFrame.new(tg[1].part.Position) or tg[1].part end
            end
        end
        return oldIndex(self, key)
    end)
end)

-- ============ RAYFIELD TABS ============
local TabPlayer = Window:CreateTab("Player", 4483362458)
local TabESP = Window:CreateTab("ESP", 4483362458)
local TabCombat = Window:CreateTab("Combat", 4483362458)

-- Player Tab
local SectionInfo = TabPlayer:CreateSection("Account Info")
local infoLabel = TabPlayer:CreateLabel("Loading...")
local age = LocalPlayer.AccountAge or 0
local created = os.date("%Y-%m-%d", os.time() - (age * 86400))
infoLabel:Set("Nick: " .. LocalPlayer.Name .. "\nDisplay: " .. LocalPlayer.DisplayName .. "\nUserID: " .. LocalPlayer.UserId .. "\nCreated: " .. created .. "\nAge: " .. age .. " days")

-- ESP Tab
TabESP:CreateToggle({ Name = "Master ESP", CurrentValue = Config.ESP.Enabled, Flag = "ESP_Enabled", Callback = function(v) Config.ESP.Enabled = v end })
TabESP:CreateToggle({ Name = "Boxes", CurrentValue = Config.ESP.Boxes, Flag = "ESP_Boxes", Callback = function(v) Config.ESP.Boxes = v end })
TabESP:CreateToggle({ Name = "Skeletons", CurrentValue = Config.ESP.Skeletons, Flag = "ESP_Skel", Callback = function(v) Config.ESP.Skeletons = v end })
TabESP:CreateToggle({ Name = "Tracers", CurrentValue = Config.ESP.Tracers, Flag = "ESP_Tracers", Callback = function(v) Config.ESP.Tracers = v end })
TabESP:CreateSlider({ Name = "Max Distance", Range = {100, 5000}, Increment = 100, CurrentValue = 2000, Flag = "ESP_Dist", Callback = function(v) Config.ESP.MaxDistance = v end })
TabESP:CreateSlider({ Name = "Box Thickness", Range = {1, 5}, Increment = 1, CurrentValue = 1, Flag = "ESP_Thick", Callback = function(v) Config.ESP.BoxThickness = v end })
TabESP:CreateToggle({ Name = "Show FOV", CurrentValue = Config.FOVCircle.Show, Flag = "FOV_Show", Callback = function(v) Config.FOVCircle.Show = v end })
TabESP:CreateSlider({ Name = "FOV Radius", Range = {50, 400}, Increment = 10, CurrentValue = 120, Flag = "FOV_Rad", Callback = function(v) Config.FOVCircle.Radius = v end })

-- Combat Tab
TabCombat:CreateToggle({ Name = "Aimbot Enabled", CurrentValue = Config.Aimbot.Enabled, Flag = "Aim_Enabled", Callback = function(v) Config.Aimbot.Enabled = v end })
TabCombat:CreateSlider({ Name = "Aimbot FOV", Range = {20, 300}, Increment = 10, CurrentValue = 120, Flag = "Aim_FOV", Callback = function(v) Config.Aimbot.FOV = v end })
TabCombat:CreateSlider({ Name = "Smoothing", Range = {1, 100}, Increment = 1, CurrentValue = 15, Flag = "Aim_Smooth", Callback = function(v) Config.Aimbot.Smoothing = v / 100 end })
TabCombat:CreateKeybind({ Name = "Aimbot Key", CurrentKeybind = "Q", Flag = "Aim_Key", Callback = function(v) Config.Aimbot.Keybind = v end })

-- Dropdown для части тела
TabCombat:CreateDropdown({
    Name = "Target Part",
    Options = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "LeftFoot", "RightFoot"},
    CurrentOption = {"Head"},
    MultipleOptions = false,
    Flag = "Aim_Part",
    Callback = function(option)
        local part = type(option) == "table" and option[1] or option
        Config.Aimbot.TargetPart = part
    end,
})

TabCombat:CreateToggle({ Name = "Silent Aim", CurrentValue = Config.SilentAim.Enabled, Flag = "Silent_Enabled", Callback = function(v) Config.SilentAim.Enabled = v end })
TabCombat:CreateSlider({ Name = "Silent FOV", Range = {20, 300}, Increment = 10, CurrentValue = 150, Flag = "Silent_FOV", Callback = function(v) Config.SilentAim.FOV = v end })
TabCombat:CreateKeybind({ Name = "Silent Key", CurrentKeybind = "E", Flag = "Silent_Key", Callback = function(v) Config.SilentAim.Keybind = v end })

-- ============ MAIN LOOP ============
RunService.RenderStepped:Connect(function()
    updateESP()
    doAimbot()
    FOVCircle.Radius = Config.FOVCircle.Radius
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

-- ============ LIFECYCLE ============
for _, p in ipairs(Players:GetPlayers()) do
    initESP(p)
    p.CharacterAdded:Connect(function() task.wait(0.5); initESP(p) end)
end
Players.PlayerAdded:Connect(function(p)
    initESP(p)
    p.CharacterAdded:Connect(function() task.wait(0.5); initESP(p) end)
end)
Players.PlayerRemoving:Connect(removeESP)

print("[Syrphix] Full script loaded.")