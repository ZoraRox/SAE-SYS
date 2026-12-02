local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/ZoraRox/RooxHub/refs/heads/main/test.lua"))()
local Window = Lib:CreateWindow({ Title = "Sphinx", Brand = "Sphinx", Tagline = "BornToLead" })
local CurrentRarityNames = {
    "Common",
    "Uncommon",
    "Rare",
    "Epic",
    "Legendary",
    "Cosmic",
    "Secret",
    "Divine",
    "Immortal"
}

local RARITY_INDEX = {}

local function RebuildRarityIndex()
    for k in pairs(RARITY_INDEX) do
        RARITY_INDEX[k] = nil
    end
    for i, name in ipairs(CurrentRarityNames) do
        RARITY_INDEX[name] = i
    end
end

RebuildRarityIndex()

local function NormalizeRarityNames(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    for _, v in ipairs(raw) do
        if type(v) == "string" then
            out[#out + 1] = v
            elseif type(v) == "table" then
            local n = v.Name or v.name or v.DisplayName or v[1]
            if type(n) == "string" then
                out[#out + 1] = n
            end
        end
    end
    if #out > 0 then
        return out
    end
    local tmp = {}
    for k, v in pairs(raw) do
        if type(k) == "string" then
            local ord = 999
            if type(v) == "table" then
                ord = v.Index or v.Order or v.Id or v.Rank or v.Value or 999
            end
            tmp[#tmp + 1] = { name = k, ord = ord }
        end
    end
    table.sort(tmp, function(a, b)
        return a.ord < b.ord
    end)
    for _, e in ipairs(tmp) do
        out[#out + 1] = e.name
    end
    return out
end

local CurrentRankRarity = {
    [10] = { 1, 2, 3, 4, 4, 5, 6, 7, 8, 9 },
    [8] = { 1, 2, 3, 4, 4, 5, 6, 7 },
    [6] = { 1, 2, 3, 4, 5, 7 },
    [5] = { 1, 2, 3, 4, 5 }
}

local CurrentBiomeN = {
    Chicken = 5,
    Frog = 6,
    Scorpion = 8,
    Crocodile = 10,
    Spider = 10,
    Mammoth = 10,
    Rex = 10,
    Whale = 10,
    Kraken = 10,
    Dragon = 10,
    Ogre = 10,
    Guardian = 10,
    Titan = 10,
    Santa = 10
}

local CurrentExclusive = {
    Ginger = { 3, 4, 5, 6, 7, 8 },
    Glitch = { 9 },
    Aurora = { 3, 4, 5, 6, 7, 8 }
}

local DataModule = nil

local function SyncData()
    pcall(function()
        local petGame = ReplicatedStorage:FindFirstChild("PetGame")
        if petGame then
            local dataMod = petGame:FindFirstChild("Data")
            if dataMod then
                local mod = require(dataMod)
                if mod then
                    DataModule = mod
                    if type(mod.Rarities) == "table" then
                        local names = NormalizeRarityNames(mod.Rarities)
                        if #names > 0 then
                            CurrentRarityNames = names
                            RebuildRarityIndex()
                        end
                    end
                    if type(mod.RankRarity) == "table" then
                        CurrentRankRarity = mod.RankRarity
                    end
                    if type(mod.Biomes) == "table" then
                        for k, v in pairs(mod.Biomes) do
                            if type(v) == "table" and v.n then
                                if type(k) == "string" then
                                    CurrentBiomeN[k] = v.n
                                end
                                if type(v.Name) == "string" then
                                    CurrentBiomeN[v.Name] = v.n
                                end
                                if type(v.Creature) == "string" then
                                    CurrentBiomeN[v.Creature] = v.n
                                end
                            end
                        end
                    end
                    if type(mod.Exclusive) == "table" then
                        for k, v in pairs(mod.Exclusive) do
                            if type(v) == "table" then
                                if type(k) == "string" then
                                    CurrentExclusive[k] = v
                                end
                                if type(v.Name) == "string" then
                                    CurrentExclusive[v.Name] = v
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

SyncData()

local function GetRarityIndex(creature, rank)
    rank = tonumber(rank)
    if not rank then
        return nil
    end
    if DataModule and DataModule.info then
        local ok, info = pcall(function()
            return DataModule.info(creature .. ":" .. tostring(rank))
        end)
        if ok and info and info.rarity then
            return tonumber(info.rarity)
        end
    end
    local ex = CurrentExclusive[creature]
    if ex then
        if type(ex) == "table" then
            if ex.rarity then
                return ex.rarity[rank]
            end
            return ex[rank]
        end
    end
    local n = CurrentBiomeN[creature] or 10
    local tbl = CurrentRankRarity[n] or CurrentRankRarity[10]
    local r = tbl[rank]
    if r then
        return r
    end
    if rank >= 1 and rank <= 9 then
        return rank
    end
    return nil
end

local function GetRarityColor(name)
    if name == "Common" then
        return Color3.fromRGB(180, 180, 180)
    end
    if name == "Uncommon" then
        return Color3.fromRGB(80, 200, 80)
    end
    if name == "Rare" then
        return Color3.fromRGB(80, 140, 255)
    end
    if name == "Epic" then
        return Color3.fromRGB(170, 80, 255)
    end
    if name == "Legendary" then
        return Color3.fromRGB(255, 200, 40)
    end
    if name == "Cosmic" then
        return Color3.fromRGB(0, 220, 255)
    end
    if name == "Secret" then
        return Color3.fromRGB(255, 80, 180)
    end
    if name == "Divine" then
        return Color3.fromRGB(255, 255, 255)
    end
    if name == "Immortal" then
        return Color3.fromRGB(255, 60, 60)
    end
    return Color3.fromRGB(255, 255, 255)
end

local SelectedRarityIndices = {}
local SelectedZones = {}
local SelectedZoneCreatures = {}
local SelectedMode = "Instant"
local MaxMount = 1
local TakenEggs = {}
local AutoStealEnabled = false
local StealLoopRunning = false
local AntiGuardEnabled = false
local AntiGuardLoopRunning = false
local AntiGuardBusy = false
local PlaceEggEnabled = false
local PlaceLoopRunning = false
local SelectedPlaceRarities = {}
local AutoEquipEnabled = false
local AutoEquipLoopRunning = false
local EspEggEnabled = false
local EspEggLoopRunning = false
local SelectedEspRarities = {}
local EspPlayerEnabled = false
local EspPlayerLoopRunning = false
local SelectedTeleportPlayer = nil
local SelectedTeleportZone = nil
local WalkSpeedValue = 16
local JumpPowerValue = 50
local InfJumpEnabled = false
local CreatureToZone = {}
local ZoneLabelToCreature = {}
local ZoneLabelToTier = {}
local CameraLocked = false
local SavedCameraCFrame = nil

local function BuildZoneData()
    for k in pairs(CreatureToZone) do
        CreatureToZone[k] = nil
    end
    for k in pairs(ZoneLabelToCreature) do
        ZoneLabelToCreature[k] = nil
    end
    for k in pairs(ZoneLabelToTier) do
        ZoneLabelToTier[k] = nil
    end
    local spawns = workspace:FindFirstChild("CreatureSpawns")
    if not spawns then
        return
    end
    for _, child in ipairs(spawns:GetChildren()) do
        if child.Name ~= "HidePads" then
            local rawName = child.Name
            local tier = child:GetAttribute("Tier")
            local numPrefix = rawName:match("^(%d+)_")
            local creature = rawName:gsub("^%d+_", "")
            if not tier and numPrefix then
                tier = tonumber(numPrefix)
            end
            if not tier then
                tier = 1
            end
            tier = tonumber(tier) or 1
            CreatureToZone[creature] = tier
            local label = creature .. " [Zone " .. tostring(tier) .. "]"
            ZoneLabelToCreature[label] = creature
            ZoneLabelToTier[label] = tier
        end
    end
end

local function GetZoneList()
    BuildZoneData()
    local list = {}
    for label in pairs(ZoneLabelToCreature) do
        list[#list + 1] = label
    end
    table.sort(list, function(a, b)
        local ta = ZoneLabelToTier[a] or 999
        local tb = ZoneLabelToTier[b] or 999
        if ta ~= tb then
            return ta < tb
        end
        return a < b
    end)
    return list
end

BuildZoneData()

local function GetPlayerList()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            list[#list + 1] = plr.Name
        end
    end
    table.sort(list)
    return list
end

local function LockCamera()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    if not CameraLocked then
        SavedCameraCFrame = cam.CFrame
        CameraLocked = true
    end
    cam.CameraType = Enum.CameraType.Scriptable
    if SavedCameraCFrame then
        cam.CFrame = SavedCameraCFrame
    end
end

local function UnlockCamera()
    if not CameraLocked then
        return
    end
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if cam then
        cam.CameraType = Enum.CameraType.Custom
        if hum then
            cam.CameraSubject = hum
        end
    end
    CameraLocked = false
    SavedCameraCFrame = nil
end

local function IsGuiVisible(obj)
    if not obj then
        return false
    end
    local cur = obj
    while cur do
        if cur:IsA("GuiObject") then
            if cur.Visible == false then
                return false
            end
        end
        if cur:IsA("ScreenGui") then
            if cur.Enabled == false then
                return false
            end
        end
        cur = cur.Parent
        if cur and cur:IsA("PlayerGui") then
            break
        end
    end
    return true
end

local function IsDropVisible()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return false
    end
    local hud = pg:FindFirstChild("RunHUD")
    if not hud then
        return false
    end
    local bottom = hud:FindFirstChild("Bottom")
    if not bottom then
        return false
    end
    local drop = bottom:FindFirstChild("Drop")
    if not drop then
        return false
    end
    return IsGuiVisible(drop)
end

local function IsRunVisible()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return false
    end
    local hud = pg:FindFirstChild("RunHUD")
    if not hud then
        return false
    end
    local top = hud:FindFirstChild("Top")
    if top then
        local run = top:FindFirstChild("Run")
        if run then
            return IsGuiVisible(run)
        end
    end
    local run2 = hud:FindFirstChild("Run", true)
    if not run2 then
        return false
    end
    return IsGuiVisible(run2)
end

local function GetEggPosition(egg)
    local ok, pos = pcall(function()
        if egg:IsA("BasePart") then
            return egg.Position
        end
        if egg.PrimaryPart then
            return egg.PrimaryPart.Position
        end
        local part = egg:FindFirstChildWhichIsA("BasePart", true)
        if part then
            return part.Position
        end
        return egg:GetPivot().Position
    end)
    if ok then
        return pos
    end
    return nil
end

local function GetRareInnerEgg(model)
    if model:GetAttribute("Creature") ~= nil or model:GetAttribute("Rank") ~= nil then
        return model
    end
    local children = model:GetChildren()
    if #children == 0 then
        return nil
    end
    for _, child in ipairs(children) do
        if child:GetAttribute("Creature") ~= nil or child:GetAttribute("Rank") ~= nil then
            return child
        end
    end
    for _, child in ipairs(children) do
        for _, desc in ipairs(child:GetDescendants()) do
            if desc:GetAttribute("Creature") ~= nil or desc:GetAttribute("Rank") ~= nil then
                return desc
            end
        end
    end
    return children[1]
end

local function FireInteract(egg)
    for _, desc in ipairs(egg:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            pcall(function()
                fireproximityprompt(desc)
            end)
        end
    end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        for _, r in ipairs(remotes:GetDescendants()) do
            if r:IsA("RemoteEvent") then
                local n = string.lower(r.Name)
                if string.find(n, "interact") or string.find(n, "pick") or string.find(n, "steal") or string.find(n, "grab") or string.find(n, "carry") or string.find(n, "egg") then
                    pcall(function()
                        r:FireServer(egg)
                    end)
                end
            end
        end
    end
    for _, r in ipairs(ReplicatedStorage:GetChildren()) do
        if r:IsA("RemoteEvent") and string.find(string.lower(r.Name), "interact") then
            pcall(function()
                r:FireServer(egg)
            end)
        end
    end
end

local function FindBestTargetForMount(hrp, mountCreature)
    local best = nil
    local bestDist = math.huge
    local hrpPos = hrp.Position
    local function TryEgg(egg, fallback)
        if TakenEggs[egg] then
            return
        end
        local creature = egg:GetAttribute("Creature")
        if creature == nil and fallback then
            creature = fallback:GetAttribute("Creature")
        end
        local rank = egg:GetAttribute("Rank")
        if rank == nil and fallback then
            rank = fallback:GetAttribute("Rank")
        end
        if creature and rank ~= nil then
            local passCreature = true
            if mountCreature then
                passCreature = creature == mountCreature
            end
            local passRarity = true
            if next(SelectedRarityIndices) ~= nil then
                local rIdx = GetRarityIndex(creature, rank)
                if not rIdx or not SelectedRarityIndices[rIdx] then
                    passRarity = false
                end
            end
            local passZone = true
            if next(SelectedZones) ~= nil then
                local z = CreatureToZone[creature]
                if not z or not SelectedZones[z] then
                    passZone = false
                end
            end
            if passCreature and passRarity and passZone then
                local pos = GetEggPosition(egg)
                if pos then
                    local d = (pos - hrpPos).Magnitude
                    if d < bestDist then
                        bestDist = d
                        best = egg
                    end
                end
            end
        end
    end
    local eggsFolder = workspace:FindFirstChild("Eggs")
    if eggsFolder then
        for _, egg in ipairs(eggsFolder:GetChildren()) do
            TryEgg(egg, nil)
        end
    end
    local rareFolder = workspace:FindFirstChild("EggsRare")
    if rareFolder then
        for _, model in ipairs(rareFolder:GetChildren()) do
            if #model:GetChildren() > 0 then
                local inner = GetRareInnerEgg(model)
                if inner then
                    TryEgg(inner, model)
                end
            end
        end
    end
    return best
end

local function ResetCharacter()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            hum.Health = 0
            else
            pcall(function()
                char:BreakJoints()
            end)
        end
    end
    local deadline = os.clock() + 5
    local hrp = nil
    while os.clock() < deadline do
        local c = LocalPlayer.Character
        if c then
            local h = c:FindFirstChild("HumanoidRootPart")
            local hum = c:FindFirstChildOfClass("Humanoid")
            if h and hum and hum.Health > 0 then
                hrp = h
                break
            end
        end
        task.wait(0.1)
    end
    task.wait(0.3)
    return hrp
end

local function AntiGuardLoop()
    if AntiGuardLoopRunning then
        return
    end
    AntiGuardLoopRunning = true
    while AntiGuardEnabled do
        if IsRunVisible() and not AntiGuardBusy then
            AntiGuardBusy = true
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local lastCFrame = hrp.CFrame
                hrp.CFrame = CFrame.new(4, 5, 6)
                task.wait(0.2)
                local start = os.clock()
                while AntiGuardEnabled and IsRunVisible() and os.clock() - start < 2 do
                    local c2 = LocalPlayer.Character
                    local h2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                    if h2 then
                        h2.CFrame = CFrame.new(4, 5, 6)
                    end
                    task.wait(0.1)
                end
                local c3 = LocalPlayer.Character
                local h3 = c3 and c3:FindFirstChild("HumanoidRootPart")
                if h3 then
                    h3.CFrame = lastCFrame
                end
                task.wait(0.5)
            end
            AntiGuardBusy = false
        end
        task.wait(0.1)
    end
    AntiGuardLoopRunning = false
end

local function StealLoop()
    if StealLoopRunning then
        return
    end
    StealLoopRunning = true
    local needInit = false
    local currentTarget = nil
    local mountCount = 0
    local mountCreature = nil
    while AutoStealEnabled do
        if SelectedMode == "Instant V2" then
            LockCamera()
            else
            UnlockCamera()
        end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            task.wait(0.2)
            else
            local isV2 = SelectedMode == "Instant V2"
            local returnWait = 0.05
            local cycleWait = 0.2
            local fireDelay = 0.7
            local initWait = 0.2
            if isV2 then
                returnWait = 0.01
                cycleWait = 0.05
                fireDelay = 0.15
                initWait = 0.1
            end
            if mountCount >= MaxMount then
                hrp.CFrame = CFrame.new(4, 5, 6)
                task.wait(returnWait)
                while AutoStealEnabled and IsDropVisible() do
                    if SelectedMode == "Instant V2" then
                        LockCamera()
                    end
                    local c2 = LocalPlayer.Character
                    local h2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                    if h2 then
                        h2.CFrame = CFrame.new(4, 5, 6)
                    end
                    task.wait(returnWait)
                end
                mountCount = 0
                mountCreature = nil
                currentTarget = nil
                needInit = false
                for k in pairs(TakenEggs) do
                    TakenEggs[k] = nil
                end
                task.wait(cycleWait)
                else
                if not currentTarget or not currentTarget.Parent then
                    currentTarget = FindBestTargetForMount(hrp, mountCreature)
                    if currentTarget then
                        needInit = true
                        if not mountCreature then
                            mountCreature = currentTarget:GetAttribute("Creature")
                        end
                        else
                        if mountCount > 0 then
                            mountCount = MaxMount
                            else
                            task.wait(0.2)
                        end
                    end
                end
                if currentTarget and currentTarget.Parent then
                    if needInit then
                        if mountCount == 0 then
                            local newHrp = ResetCharacter()
                            if newHrp then
                                hrp = newHrp
                            end
                            task.wait(initWait)
                            if isV2 then
                                LockCamera()
                            end
                        end
                        needInit = false
                    end
                    if AntiGuardBusy then
                        task.wait(0.2)
                        else
                        local pos = GetEggPosition(currentTarget)
                        if pos then
                            local c3 = LocalPlayer.Character
                            local h3 = c3 and c3:FindFirstChild("HumanoidRootPart")
                            if h3 then
                                h3.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
                            end
                        end
                        task.wait(fireDelay)
                        if not currentTarget.Parent then
                            currentTarget = nil
                            else
                            FireInteract(currentTarget)
                            mountCount = mountCount + 1
                            TakenEggs[currentTarget] = true
                            currentTarget = nil
                        end
                    end
                end
            end
        end
    end
    UnlockCamera()
    StealLoopRunning = false
end

local function FindMyBase()
    local map = workspace:FindFirstChild("Map")
    if not map then
        return nil
    end
    local bases = map:FindFirstChild("Bases")
    if not bases then
        return nil
    end
    for _, base in ipairs(bases:GetChildren()) do
        local owner = base:GetAttribute("OwnerName")
        if owner == LocalPlayer.Name or owner == LocalPlayer.DisplayName then
            return base
        end
    end
    return nil
end

local function GetFenceInfo(base)
    local fence = base:FindFirstChild("Fence")
    if not fence then
        return nil, nil
    end
    local ok, center, size = pcall(function()
        if fence:IsA("BasePart") then
            return fence.Position, fence.Size
        end
        local cf, sz = fence:GetBoundingBox()
        return cf.Position, sz
    end)
    if ok then
        return center, size
    end
    return nil, nil
end

local function GetRandomPlantPos(center, size)
    local rx = math.random(-8, 8)
    local rz = math.random(-8, 8)
    if size then
        local hx = math.floor(size.X / 2) - 1
        local hz = math.floor(size.Z / 2) - 1
        if hx < 1 then
            hx = 8
        end
        if hz < 1 then
            hz = 8
        end
        rx = math.random(-hx, hx)
        rz = math.random(-hz, hz)
    end
    return Vector3.new(center.X + rx, 0, center.Z + rz)
end

local function GetRarityFromSubText(text)
    if type(text) ~= "string" then
        return nil
    end
    local after = text:match("%)%s*(.+)$")
    if after then
        after = after:gsub("^%s+", ""):gsub("%s+$", "")
        if after ~= "" then
            return after
        end
    end
    return nil
end

local function GetPlaceRarityList()
    local seen = {}
    local list = {}
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return list
    end
    local gameUI = pg:FindFirstChild("GameUI")
    if not gameUI then
        return list
    end
    local inv = gameUI:FindFirstChild("Inventory")
    if not inv then
        return list
    end
    local grid = inv:FindFirstChild("Grid")
    if not grid then
        return list
    end
    for _, child in ipairs(grid:GetChildren()) do
        if child.Name:match("^E%d+$") then
            local sub = child:FindFirstChild("Sub")
            local rarity = sub and GetRarityFromSubText(sub.Text)
            if rarity and not seen[rarity] then
                seen[rarity] = true
                list[#list + 1] = rarity
            end
        end
    end
    table.sort(list, function(a, b)
        local ia = RARITY_INDEX[a] or 999
        local ib = RARITY_INDEX[b] or 999
        if ia ~= ib then
            return ia < ib
        end
        return a < b
    end)
    return list
end

local function GetInventoryEggNumbers()
    local list = {}
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return list
    end
    local gameUI = pg:FindFirstChild("GameUI")
    if not gameUI then
        return list
    end
    local inv = gameUI:FindFirstChild("Inventory")
    if not inv then
        return list
    end
    local grid = inv:FindFirstChild("Grid")
    if not grid then
        return list
    end
    local hasFilter = next(SelectedPlaceRarities) ~= nil
    for _, child in ipairs(grid:GetChildren()) do
        local numStr = child.Name:match("^E(%d+)$")
        if numStr then
            local n = tonumber(numStr)
            if n then
                local pass = true
                if hasFilter then
                    local sub = child:FindFirstChild("Sub")
                    local rarity = sub and GetRarityFromSubText(sub.Text)
                    if not rarity or not SelectedPlaceRarities[rarity] then
                        pass = false
                    end
                end
                if pass then
                    list[#list + 1] = n
                end
            end
        end
    end
    table.sort(list)
    return list
end

local function PlaceLoop()
    if PlaceLoopRunning then
        return
    end
    PlaceLoopRunning = true
    while PlaceEggEnabled do
        local myBase = FindMyBase()
        if not myBase then
            task.wait(0.3)
            else
            local center, size = GetFenceInfo(myBase)
            if not center then
                task.wait(0.3)
                else
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then
                    task.wait(0.3)
                    else
                    hrp.CFrame = CFrame.new(center + Vector3.new(0, 3, 0))
                    task.wait(0.2)
                    local nums = GetInventoryEggNumbers()
                    if #nums == 0 then
                        task.wait(0.3)
                        else
                        for _, num in ipairs(nums) do
                            if not PlaceEggEnabled then
                                break
                            end
                            local action = nil
                            local petGame = ReplicatedStorage:FindFirstChild("PetGame")
                            if petGame then
                                local remotes = petGame:FindFirstChild("Remotes")
                                if remotes then
                                    action = remotes:FindFirstChild("Action")
                                end
                            end
                            if action then
                                pcall(function()
                                    action:FireServer("TakeEgg", num)
                                end)
                            end
                            task.wait(0.12)
                            local eggDrop = ReplicatedStorage:FindFirstChild("EggDrop")
                            if eggDrop then
                                local plantPos = GetRandomPlantPos(center, size)
                                pcall(function()
                                    eggDrop:FireServer("Plant", plantPos)
                                end)
                            end
                            task.wait(0.18)
                        end
                        task.wait(0.2)
                    end
                end
            end
        end
    end
    PlaceLoopRunning = false
end

local function AutoEquipLoop()
    if AutoEquipLoopRunning then
        return
    end
    AutoEquipLoopRunning = true
    while AutoEquipEnabled do
        local petGame = ReplicatedStorage:FindFirstChild("PetGame")
        local remotes = petGame and petGame:FindFirstChild("Remotes")
        local action = remotes and remotes:FindFirstChild("Action")
        if action then
            pcall(function()
                action:FireServer("EquipBest")
            end)
        end
        task.wait(1)
    end
    AutoEquipLoopRunning = false
end

local function ClearEspEgg()
    local eggsFolder = workspace:FindFirstChild("Eggs")
    if eggsFolder then
        for _, egg in ipairs(eggsFolder:GetChildren()) do
            local hl = egg:FindFirstChild("SphinxESP")
            if hl then
                hl:Destroy()
            end
        end
    end
    local rareFolder = workspace:FindFirstChild("EggsRare")
    if rareFolder then
        for _, model in ipairs(rareFolder:GetChildren()) do
            local inner = GetRareInnerEgg(model)
            if inner then
                local hl = inner:FindFirstChild("SphinxESP")
                if hl then
                    hl:Destroy()
                end
            end
            local hl2 = model:FindFirstChild("SphinxESP")
            if hl2 then
                hl2:Destroy()
            end
        end
    end
end

local function EspEggLoop()
    if EspEggLoopRunning then
        return
    end
    EspEggLoopRunning = true
    while EspEggEnabled do
        local function ProcessEgg(egg, fallback)
            local creature = egg:GetAttribute("Creature")
            if creature == nil and fallback then
                creature = fallback:GetAttribute("Creature")
            end
            local rank = egg:GetAttribute("Rank")
            if rank == nil and fallback then
                rank = fallback:GetAttribute("Rank")
            end
            local pass = false
            local rarityName = nil
            if creature and rank ~= nil then
                local rIdx = GetRarityIndex(creature, rank)
                if rIdx then
                    rarityName = CurrentRarityNames[rIdx]
                end
                if next(SelectedEspRarities) == nil then
                    pass = true
                    elseif rIdx and SelectedEspRarities[rIdx] then
                    pass = true
                end
            end
            local hl = egg:FindFirstChild("SphinxESP")
            if pass then
                if not hl then
                    local h = Instance.new("Highlight")
                    h.Name = "SphinxESP"
                    h.Adornee = egg
                    h.FillTransparency = 0.5
                    h.OutlineTransparency = 0
                    local col = GetRarityColor(rarityName or "Common")
                    h.FillColor = col
                    h.OutlineColor = col
                    h.Parent = egg
                    else
                    local col = GetRarityColor(rarityName or "Common")
                    hl.FillColor = col
                    hl.OutlineColor = col
                end
                else
                if hl then
                    hl:Destroy()
                end
            end
        end
        local eggsFolder = workspace:FindFirstChild("Eggs")
        if eggsFolder then
            for _, egg in ipairs(eggsFolder:GetChildren()) do
                ProcessEgg(egg, nil)
            end
        end
        local rareFolder = workspace:FindFirstChild("EggsRare")
        if rareFolder then
            for _, model in ipairs(rareFolder:GetChildren()) do
                if #model:GetChildren() > 0 then
                    local inner = GetRareInnerEgg(model)
                    if inner then
                        ProcessEgg(inner, model)
                    end
                end
            end
        end
        task.wait(0.3)
    end
    ClearEspEgg()
    EspEggLoopRunning = false
end

local function ClearEspPlayer()
    for _, plr in ipairs(Players:GetPlayers()) do
        local char = plr.Character
        if char then
            local hl = char:FindFirstChild("SphinxESPPlayer")
            if hl then
                hl:Destroy()
            end
            local bill = char:FindFirstChild("SphinxESPBill")
            if bill then
                bill:Destroy()
            end
        end
    end
end

local function EspPlayerLoop()
    if EspPlayerLoopRunning then
        return
    end
    EspPlayerLoopRunning = true
    while EspPlayerEnabled do
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local char = plr.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local hl = char:FindFirstChild("SphinxESPPlayer")
                        if not hl then
                            local h = Instance.new("Highlight")
                            h.Name = "SphinxESPPlayer"
                            h.Adornee = char
                            h.FillTransparency = 0.6
                            h.OutlineTransparency = 0
                            h.FillColor = Color3.fromRGB(255, 80, 80)
                            h.OutlineColor = Color3.fromRGB(255, 80, 80)
                            h.Parent = char
                        end
                        local bill = char:FindFirstChild("SphinxESPBill")
                        if not bill then
                            local b = Instance.new("BillboardGui")
                            b.Name = "SphinxESPBill"
                            b.Size = UDim2.new(0, 120, 0, 30)
                            b.StudsOffset = Vector3.new(0, 3, 0)
                            b.AlwaysOnTop = true
                            b.Parent = char
                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Text = plr.Name
                            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                            lbl.TextStrokeTransparency = 0.3
                            lbl.TextScaled = true
                            lbl.Font = Enum.Font.GothamBold
                            lbl.Parent = b
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
    ClearEspPlayer()
    EspPlayerLoopRunning = false
end

local function TeleportToPlayer(name)
    if not name then
        return
    end
    local target = Players:FindFirstChild(name)
    if not target then
        return
    end
    local tChar = target.Character
    local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
    local myChar = LocalPlayer.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if tHrp and myHrp then
        myHrp.CFrame = CFrame.new(tHrp.Position + Vector3.new(0, 3, 0))
    end
end

local function TeleportToZone(label)
    if not label then
        return
    end
    BuildZoneData()
    local creature = ZoneLabelToCreature[label]
    local tier = ZoneLabelToTier[label]
    if not creature and not tier then
        local t = label:match("%[Zone%s*(%d+)%]")
        if t then
            tier = tonumber(t)
        end
        creature = label:gsub("%s*%[Zone.*", "")
    end
    local spawns = workspace:FindFirstChild("CreatureSpawns")
    if not spawns then
        return
    end
    local targetSpawn = nil
    for _, child in ipairs(spawns:GetChildren()) do
        if child.Name ~= "HidePads" then
            local cName = child.Name:gsub("^%d+_", "")
            local cTier = child:GetAttribute("Tier")
            if not cTier then
                local np = child.Name:match("^(%d+)_")
                if np then
                    cTier = tonumber(np)
                end
            end
            if cName == creature and tonumber(cTier) == tonumber(tier) then
                targetSpawn = child
                break
            end
        end
    end
    if not targetSpawn then
        return
    end
    local pos = nil
    pcall(function()
        if targetSpawn:IsA("BasePart") then
            pos = targetSpawn.Position
            else
            pos = targetSpawn:GetPivot().Position
        end
    end)
    if not pos then
        return
    end
    local myChar = LocalPlayer.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if myHrp then
        myHrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
end

local function ApplySpeed()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if WalkSpeedValue ~= 16 then
            hum.WalkSpeed = WalkSpeedValue
        end
        if JumpPowerValue ~= 50 then
            hum.JumpPower = JumpPowerValue
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.3)
        pcall(ApplySpeed)
    end
end)

UserInputService.JumpRequest:Connect(function()
    if InfJumpEnabled then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

local FeatureGroup = Window:Group({ Title = "Feature", Icon = "layers" })
local StealTab = FeatureGroup:Tab({ Title = "Steal", Icon = "target", Subtitle = "Auto Steal" })
local BaseTab = FeatureGroup:Tab({ Title = "Base", Icon = "home", Subtitle = "Auto Place" })
local EspTab = FeatureGroup:Tab({ Title = "ESP", Icon = "eye", Subtitle = "Esp Egg Player" })
local TeleportTab = FeatureGroup:Tab({ Title = "Teleport", Icon = "compass", Subtitle = "Teleport Player Zone" })
local MiscTab = FeatureGroup:Tab({ Title = "Misc", Icon = "settings", Subtitle = "Speed Jump" })
local AutoStealAcc = StealTab:Accordion({ Title = "Auto Steal", Icon = "flame", Column = 1 })
local AntiGuardAcc = StealTab:Accordion({ Title = "Anti Guard", Icon = "shield", Column = 1 })
local FilterAcc = StealTab:Accordion({ Title = "Filter", Icon = "filter", Column = 2 })
local AutoPlaceAcc = BaseTab:Accordion({ Title = "Auto Place", Icon = "box", Column = 1 })
local AutoEquipAcc = BaseTab:Accordion({ Title = "Auto Equip", Icon = "crown", Column = 2 })
local EspEggAcc = EspTab:Accordion({ Title = "Esp Egg", Icon = "sparkles", Column = 1 })
local EspPlayerAcc = EspTab:Accordion({ Title = "Esp Player", Icon = "users", Column = 2 })
local TeleportPlayerAcc = TeleportTab:Accordion({ Title = "Player", Icon = "user", Column = 1 })
local TeleportZoneAcc = TeleportTab:Accordion({ Title = "Zone", Icon = "globe", Column = 2 })
local WalkSpeedAcc = MiscTab:Accordion({ Title = "Walkspeed", Icon = "gauge", Column = 1 })
local JumpPowerAcc = MiscTab:Accordion({ Title = "Jumppower", Icon = "trending-up", Column = 2 })
local InfJumpAcc = MiscTab:Accordion({ Title = "Inf Jump", Icon = "repeat", Column = 1 })
local StealToggle = AutoStealAcc:Toggle({
    Title = "Auto Steal",
    Flag = "AutoSteal",
    Default = false,
    Callback = function(v)
        AutoStealEnabled = v == true
        if AutoStealEnabled then
            task.spawn(StealLoop)
            else
            UnlockCamera()
        end
    end
})

local ModeDropdown = AutoStealAcc:Dropdown({
    Title = "Mode Steal",
    Flag = "ModeSteal",
    Options = { "Instant", "Instant V2" },
    Multi = false,
    Callback = function(v)
        if type(v) == "table" then
            local found = v[1]
            if not found then
                for k, val in pairs(v) do
                    if val == true and (k == "Instant" or k == "Instant V2") then
                        found = k
                        break
                    end
                    if type(k) == "string" and (k == "Instant" or k == "Instant V2") then
                        found = k
                        break
                    end
                end
            end
            if found then
                SelectedMode = tostring(found)
                if SelectedMode == "Instant" then
                    UnlockCamera()
                end
            end
            elseif v ~= nil then
            SelectedMode = tostring(v)
            if SelectedMode == "Instant" then
                UnlockCamera()
            end
        end
    end
})

local MaxMountTextbox = AutoStealAcc:Textbox({
    Title = "Max Mount",
    Flag = "MaxMount",
    Default = "1",
    Placeholder = "1",
    Callback = function(v)
        local n = tonumber(tostring(v))
        if n then
            if n < 1 then
                n = 1
            end
            if n > 10 then
                n = 10
            end
            MaxMount = math.floor(n)
        end
    end
})

local AntiGuardToggle = AntiGuardAcc:Toggle({
    Title = "Anti Guard",
    Flag = "AntiGuard",
    Default = false,
    Callback = function(v)
        AntiGuardEnabled = v == true
        if AntiGuardEnabled then
            task.spawn(AntiGuardLoop)
        end
    end
})

local ZoneDropdown = FilterAcc:Dropdown({
    Title = "Zone Filter",
    Flag = "ZoneFilter",
    Options = GetZoneList(),
    Multi = true,
    Callback = function(v)
        SelectedZones = {}
        SelectedZoneCreatures = {}
        if type(v) == "table" then
            for _, label in ipairs(v) do
                local s = tostring(label)
                local tier = ZoneLabelToTier[s]
                local creature = ZoneLabelToCreature[s]
                if tier then
                    SelectedZones[tier] = true
                end
                if creature then
                    SelectedZoneCreatures[creature] = true
                end
                if not tier and not creature then
                    local t = s:match("%[Zone%s*(%d+)%]")
                    if t then
                        SelectedZones[tonumber(t)] = true
                    end
                    local c = s:gsub("%s*%[Zone.*", "")
                    if c ~= "" then
                        SelectedZoneCreatures[c] = true
                    end
                end
            end
            elseif v ~= nil then
            local s = tostring(v)
            local tier = ZoneLabelToTier[s]
            local creature = ZoneLabelToCreature[s]
            if tier then
                SelectedZones[tier] = true
            end
            if creature then
                SelectedZoneCreatures[creature] = true
            end
        end
    end
})

local RarityDropdown = FilterAcc:Dropdown({
    Title = "Rarity Filter",
    Flag = "RarityFilter",
    Options = CurrentRarityNames,
    Multi = true,
    Callback = function(v)
        SelectedRarityIndices = {}
        if type(v) == "table" then
            for _, name in ipairs(v) do
                local idx = RARITY_INDEX[tostring(name)]
                if idx then
                    SelectedRarityIndices[idx] = true
                end
            end
            elseif v ~= nil then
            local idx = RARITY_INDEX[tostring(v)]
            if idx then
                SelectedRarityIndices[idx] = true
            end
        end
    end
})

local PlaceRarityDropdown = AutoPlaceAcc:Dropdown({
    Title = "Rarity",
    Flag = "PlaceRarityFilter",
    Options = GetPlaceRarityList(),
    Multi = true,
    Callback = function(v)
        SelectedPlaceRarities = {}
        if type(v) == "table" then
            for _, name in ipairs(v) do
                SelectedPlaceRarities[tostring(name)] = true
            end
            for k, val in pairs(v) do
                if val == true and type(k) == "string" then
                    SelectedPlaceRarities[k] = true
                end
            end
            elseif v ~= nil then
            SelectedPlaceRarities[tostring(v)] = true
        end
    end
})

local PlaceEggToggle = AutoPlaceAcc:Toggle({
    Title = "Place Egg",
    Flag = "PlaceEgg",
    Default = false,
    Callback = function(v)
        PlaceEggEnabled = v == true
        if PlaceEggEnabled then
            task.spawn(PlaceLoop)
        end
    end
})

local AutoEquipToggle = AutoEquipAcc:Toggle({
    Title = "Auto Equip Best",
    Flag = "AutoEquipBest",
    Default = false,
    Callback = function(v)
        AutoEquipEnabled = v == true
        if AutoEquipEnabled then
            task.spawn(AutoEquipLoop)
        end
    end
})

local EspEggRarityDropdown = EspEggAcc:Dropdown({
    Title = "Rarity",
    Flag = "EspEggRarity",
    Options = CurrentRarityNames,
    Multi = true,
    Callback = function(v)
        SelectedEspRarities = {}
        if type(v) == "table" then
            for _, name in ipairs(v) do
                local idx = RARITY_INDEX[tostring(name)]
                if idx then
                    SelectedEspRarities[idx] = true
                end
            end
            for k, val in pairs(v) do
                if val == true and type(k) == "string" then
                    local idx = RARITY_INDEX[k]
                    if idx then
                        SelectedEspRarities[idx] = true
                    end
                end
            end
            elseif v ~= nil then
            local idx = RARITY_INDEX[tostring(v)]
            if idx then
                SelectedEspRarities[idx] = true
            end
        end
    end
})

local EspEggToggle = EspEggAcc:Toggle({
    Title = "Esp Egg",
    Flag = "EspEgg",
    Default = false,
    Callback = function(v)
        EspEggEnabled = v == true
        if EspEggEnabled then
            task.spawn(EspEggLoop)
            else
            ClearEspEgg()
        end
    end
})

local EspPlayerToggle = EspPlayerAcc:Toggle({
    Title = "Esp Player",
    Flag = "EspPlayer",
    Default = false,
    Callback = function(v)
        EspPlayerEnabled = v == true
        if EspPlayerEnabled then
            task.spawn(EspPlayerLoop)
            else
            ClearEspPlayer()
        end
    end
})

local TeleportPlayerDropdown = TeleportPlayerAcc:Dropdown({
    Title = "Player",
    Flag = "TeleportPlayer",
    Options = GetPlayerList(),
    Multi = false,
    Callback = function(v)
        if type(v) == "table" then
            local found = v[1]
            if not found then
                for k, val in pairs(v) do
                    if val == true and type(k) == "string" then
                        found = k
                        break
                    end
                end
            end
            if found then
                SelectedTeleportPlayer = tostring(found)
            end
            elseif v ~= nil then
            SelectedTeleportPlayer = tostring(v)
        end
    end
})

local TeleportPlayerButton = TeleportPlayerAcc:Button({
    Title = "Teleport",
    Flag = "TeleportToPlayer",
    Callback = function()
        TeleportToPlayer(SelectedTeleportPlayer)
    end
})

local TeleportZoneDropdown = TeleportZoneAcc:Dropdown({
    Title = "Zone",
    Flag = "TeleportZone",
    Options = GetZoneList(),
    Multi = false,
    Callback = function(v)
        if type(v) == "table" then
            local found = v[1]
            if not found then
                for k, val in pairs(v) do
                    if val == true and type(k) == "string" then
                        found = k
                        break
                    end
                end
            end
            if found then
                SelectedTeleportZone = tostring(found)
            end
            elseif v ~= nil then
            SelectedTeleportZone = tostring(v)
        end
    end
})

local TeleportZoneButton = TeleportZoneAcc:Button({
    Title = "Teleport",
    Flag = "TeleportToZone",
    Callback = function()
        TeleportToZone(SelectedTeleportZone)
    end
})

local WalkSpeedSlider = WalkSpeedAcc:Slider({
    Title = "Walkspeed",
    Flag = "WalkSpeed",
    Min = 16,
    Max = 500,
    Default = 16,
    Callback = function(v)
        local n = tonumber(v)
        if n then
            WalkSpeedValue = n
            ApplySpeed()
        end
    end
})

local JumpPowerSlider = JumpPowerAcc:Slider({
    Title = "Jumppower",
    Flag = "JumpPower",
    Min = 50,
    Max = 500,
    Default = 50,
    Callback = function(v)
        local n = tonumber(v)
        if n then
            JumpPowerValue = n
            ApplySpeed()
        end
    end
})

local InfJumpToggle = InfJumpAcc:Toggle({
    Title = "Inf Jump",
    Flag = "InfJump",
    Default = false,
    Callback = function(v)
        InfJumpEnabled = v == true
    end
})

task.spawn(function()
    local lastRarityKey = table.concat(CurrentRarityNames, ",")
    local lastZoneKey = ""
    local lastPlaceRarityKey = table.concat(GetPlaceRarityList(), ",")
    local lastPlayerKey = table.concat(GetPlayerList(), ",")
    while true do
        task.wait(3)
        SyncData()
        local rarityKey = table.concat(CurrentRarityNames, ",")
        if rarityKey ~= lastRarityKey then
            lastRarityKey = rarityKey
            pcall(function()
                RarityDropdown:Refresh(CurrentRarityNames)
            end)
            pcall(function()
                EspEggRarityDropdown:Refresh(CurrentRarityNames)
            end)
        end
        local zlist = GetZoneList()
        local zkey = table.concat(zlist, ",")
        if zkey ~= lastZoneKey then
            lastZoneKey = zkey
            pcall(function()
                ZoneDropdown:Refresh(zlist)
            end)
            pcall(function()
                TeleportZoneDropdown:Refresh(zlist)
            end)
        end
        local plist = GetPlaceRarityList()
        local pkey = table.concat(plist, ",")
        if pkey ~= lastPlaceRarityKey then
            lastPlaceRarityKey = pkey
            pcall(function()
                PlaceRarityDropdown:Refresh(plist)
            end)
        end
        local playerList = GetPlayerList()
        local playerKey = table.concat(playerList, ",")
        if playerKey ~= lastPlayerKey then
            lastPlayerKey = playerKey
            pcall(function()
                TeleportPlayerDropdown:Refresh(playerList)
            end)
        end
    end
end)
