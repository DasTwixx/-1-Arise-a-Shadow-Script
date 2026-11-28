--============================================================
--  Hush Script · Mercury UI
--============================================================

local Mercury = loadstring(game:HttpGet("https://raw.githubusercontent.com/deeeity/mercury-lib/master/src.lua"))()

-- stop a previous execution (walk loops + notify listener)
if getgenv and getgenv().HushCleanup then
    pcall(getgenv().HushCleanup)
    getgenv().HushCleanup = nil
end

-- close a leftover Mercury UI
if getgenv and getgenv().MercuryUI then
    pcall(getgenv().MercuryUI)
    getgenv().MercuryUI = nil
end

-- custom purple theme (also selectable in Settings > Theme)
Mercury.Themes.Purple = {
    Main = Color3.fromRGB(20, 18, 26),
    Secondary = Color3.fromRGB(33, 29, 43),
    Tertiary = Color3.fromRGB(160, 110, 255),
    StrongText = Color3.fromRGB(255, 255, 255),
    WeakText = Color3.fromRGB(172, 172, 172),
}

local GUI = Mercury:Create{
    Name = "Hush Script",
    Size = UDim2.fromOffset(600, 400),
    Theme = Mercury.Themes.Purple,
    Link = "https://hush.script",
}

local FarmTab = GUI:Tab{
    Name = "Farming",
    Icon = "rbxassetid://8569322835",
}

--============================================================
--  Services / Remotes
--============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local HitEvent = Remotes and Remotes:WaitForChild("UseAbility", 10)
local ShadowRequest = Remotes and Remotes:WaitForChild("ShadowRequest", 10)
local Notify = Remotes and Remotes:WaitForChild("Notify", 10)

--============================================================
--  Data
--============================================================

local startPos = Vector3.new(16000, 3, -103)

local destinations = {
    Vector3.new(16000, 3, -103),    -- 1  Start
    Vector3.new(15998, 2, -176),    -- 2  Stage 51
    Vector3.new(16001, 2, -311),    -- 3  Stage 52
    Vector3.new(16000, 2, -446),    -- 4  Stage 53
    Vector3.new(16000, 2, -604),    -- 5  Stage 54
    Vector3.new(16000, 2, -756),    -- 6  Stage 55
    Vector3.new(16001, 2, -879),    -- 7  Stage 56
    Vector3.new(16001, 2, -1007),   -- 8  Stage 57
    Vector3.new(16000, 2, -1156),   -- 9  Stage 58
    Vector3.new(15999, 2, -1293),   -- 10 Stage 59
    Vector3.new(15998, 2, -1430),   -- 11 Stage 60
    Vector3.new(15997, 2, -1567),   -- 12 Stage 61
    Vector3.new(15996, 2, -1704),   -- 13 Stage 62
    Vector3.new(15995, 2, -1841),   -- 14 Stage 63
    Vector3.new(15994, 2, -1978),   -- 15 Stage 64
    Vector3.new(15993, 2, -2115),   -- 16 Stage 65
    Vector3.new(15992, 2, -2252),   -- 17 Stage 66
    Vector3.new(15991, 2, -2389),   -- 18 Stage 67
    Vector3.new(15990, 2, -2526),   -- 19 Stage 68
    Vector3.new(15989, 2, -2663),   -- 20 Stage 69
    Vector3.new(15988, 2, -2800),   -- 21 Stage 70
    Vector3.new(15987, 2, -2937),   -- 22 Stage 71
    Vector3.new(15986, 2, -3074),   -- 23 Stage 72
    Vector3.new(15985, 2, -3211),   -- 24 Stage 73
    Vector3.new(15984, 2, -3348),   -- 25 Stage 74
    Vector3.new(15983, 2, -3485),   -- 26 Stage 75
    Vector3.new(16027, 2.5, -3603), -- 27 Win Pad
}

--============================================================
--  State
--============================================================

local running = false
local walkToken = 0

local autoClickBasic = false
local clickToken = 0
local clickCPS = 10

local autoFuse = false
local lastFuseAt = 0
local notifyConn = nil

--============================================================
--  Farming UI
--============================================================

local status = FarmTab:Label{
    Text = "Status",
    Description = "Ready",
}

--============================================================
--  Logic
--============================================================

local function getCharacter()
    local player = Players.LocalPlayer
    local char = player.Character
    if not char or not char.Parent then
        char = player.CharacterAdded:Wait()
    end
    local hum = char:WaitForChild("Humanoid", 10)
    local root = char:WaitForChild("HumanoidRootPart", 10)
    return char, hum, root
end

-- MoveTo + WalkSpeed are re-applied every tick so attacks
-- cannot cancel the movement.
local function walkTo(target, myToken)
    local deadline = os.clock() + 30

    while running and walkToken == myToken do
        local char, hum, root = getCharacter()
        if not char or not hum or not root then
            task.wait(1)
            continue
        end

        if hum.Health <= 0 then
            return false
        end

        hum.WalkSpeed = 70
        hum:MoveTo(target)

        if (root.Position - target).Magnitude <= 10 then
            return true
        end

        if os.clock() > deadline then
            root.CFrame = CFrame.new(target)
            task.wait(1)
            return true
        end

        task.wait(0.1)
    end

    return false
end

local function runOnce(myToken)
    local char, hum, root = getCharacter()
    if not char or not hum or not root then return false end
    if hum.Health <= 0 then return false end

    hum.WalkSpeed = 70

    if (root.Position - startPos).Magnitude > 2 then
        status:SetDescription("Starting Point")
        root.CFrame = CFrame.new(startPos)
    end

    for i = 2, #destinations do
        if not running or walkToken ~= myToken then return false end

        if i == #destinations then
            status:SetDescription("Win Pad")
        else
            status:SetDescription(("Stage %d / 75"):format(i + 49))
        end

        if not walkTo(destinations[i], myToken) then
            return false
        end

        task.wait(1.5)
    end

    return true
end

--============================================================
--  Farming Controls
--============================================================

FarmTab:Toggle{
    Name = "Auto Finish W4",
    StartingState = false,
    Description = "Stages 51–75 · claims wins at the end",
    Callback = function(state)
        running = state
        walkToken += 1
        local myToken = walkToken

        if not state then
            status:SetDescription("Stopped")
            local char = Players.LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if hum and root and hum.Health > 0 then
                    hum:MoveTo(root.Position)
                end
            end
            return
        end

        status:SetDescription("Starting ...")
        GUI:Notification{
            Title = "Auto Walk",
            Text = "Started",
            Duration = 2,
        }

        task.spawn(function()
            while running and walkToken == myToken do
                local ok, finished = pcall(runOnce, myToken)

                if not running or walkToken ~= myToken then break end

                if not ok then
                    status:SetDescription("Error - retrying")
                    task.wait(2)
                elseif not finished then
                    status:SetDescription("Waiting for respawn")
                    task.wait(2)
                end

                status:SetDescription("New round")
                task.wait(1)
            end
        end)
    end,
}

FarmTab:Toggle{
    Name = "Auto Click (Basic)",
    StartingState = false,
    Description = "Spams the Basic ability",
    Callback = function(state)
        autoClickBasic = state
        clickToken += 1
        local myToken = clickToken

        if not state then
            GUI:Notification{
                Title = "Auto Click",
                Text = "Stopped",
                Duration = 2,
            }
            return
        end

        GUI:Notification{
            Title = "Auto Click",
            Text = "Basic · " .. clickCPS .. " CPS",
            Duration = 2,
        }

        task.spawn(function()
            while autoClickBasic and clickToken == myToken do
                pcall(HitEvent.FireServer, HitEvent, "Basic")
                task.wait(1 / math.max(clickCPS, 1))
            end
        end)
    end,
}

FarmTab:Slider{
    Name = "Clicks / Sec.",
    Default = 10,
    Min = 1,
    Max = 20,
    Description = "Ability spam rate",
    Callback = function(value)
        clickCPS = value
    end,
}

FarmTab:Label{
    Text = "Info",
    Description = "Delete = hide/show the UI",
}

--============================================================
--  Shadows / AutoFuser
--============================================================

local ShadowsTab = GUI:Tab{
    Name = "Shadows",
    Icon = "rbxassetid://8577523456",
}

local shadowStatus = ShadowsTab:Label{
    Text = "AutoFuser",
    Description = "Idle",
}

-- The UI's "Fuse All" button only opens the confirmation dialog.
-- The actual fusion is sent as ("FuseAll", "All") by the confirm button.
local function fuseAll()
    if not ShadowRequest then
        GUI:Notification{
            Title = "AutoFuser",
            Text = "ShadowRequest remote not found",
            Duration = 3,
        }
        return false
    end

    local ok = pcall(function()
        ShadowRequest:FireServer("FuseAll", "All")
    end)

    if ok then
        lastFuseAt = os.clock()
    end

    return ok
end

ShadowsTab:Toggle{
    Name = "AutoFuser",
    StartingState = false,
    Description = "Fuses all shadows when storage is full",
    Callback = function(state)
        autoFuse = state
        shadowStatus:SetDescription(state and "Watching for StorageFull" or "Idle")
        GUI:Notification{
            Title = "AutoFuser",
            Text = state and "Enabled" or "Disabled",
            Duration = 2,
        }
    end,
}

ShadowsTab:Button{
    Name = "Fuse All Now",
    Description = "Manual trigger",
    Callback = function()
        if fuseAll() then
            shadowStatus:SetDescription("Manual fuse sent")
            GUI:Notification{
                Title = "AutoFuser",
                Text = "FuseAll sent",
                Duration = 2,
            }
        end
    end,
}

ShadowsTab:Label{
    Text = "Info",
    Description = "Listens to Notify: StorageFull",
}

-- Notify listener
if Notify and Notify:IsA("RemoteEvent") then
    notifyConn = Notify.OnClientEvent:Connect(function(kind, amount)
        if kind ~= "StorageFull" then return end
        if not autoFuse then return end

        -- small cooldown so duplicate notifications don't spam the remote
        if os.clock() - lastFuseAt < 3 then return end

        if fuseAll() then
            shadowStatus:SetDescription(
                ("Auto-fused (%s)"):format(tostring(amount or "full"))
            )
            GUI:Notification{
                Title = "AutoFuser",
                Text = "Storage full - FuseAll sent",
                Duration = 2,
            }
        end
    end)
else
    warn("[Hush Script] Notify remote not found - AutoFuser disabled")
end

--============================================================
--  Cleanup (for re-executing the script)
--============================================================

if getgenv then
    getgenv().HushCleanup = function()
        running = false
        walkToken += 1
        autoClickBasic = false
        clickToken += 1

        if notifyConn then
            pcall(function()
                notifyConn:Disconnect()
            end)
            notifyConn = nil
        end
    end
end

GUI:Notification{
    Title = "Hush Script",
    Text = "Loaded successfully.",
    Duration = 3,
}
