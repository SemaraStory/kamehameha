-- Kamehameha Sim - Rayfield GUI
-- GUI lama (Tora Library) sudah dihapus total

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "Kamehameha Sim",
	Icon = 0,
	LoadingTitle = "Kamehameha Sim",
	LoadingSubtitle = "by Tora IsMe",
	ShowText = "Rayfield",
	Theme = "Default",
	ToggleUIKeybind = "K",
	DisableRayfieldPrompts = false,
	DisableBuildWarnings = false,
	ConfigurationSaving = {
		Enabled = false,
		FolderName = nil,
		FileName = "KamehamehaSim"
	},
	Discord = {
		Enabled = false,
		Invite = "",
		RememberJoins = true
	},
	KeySystem = false
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

_G.SelectedPower = "Kamehameha"
_G.EXP = false
_G.NPCFARM = false
_G.PLAYERFARM = false
_G.Mash = false

local tpwalk_speed = 1

-- token biar loop nggak dobel kalau toggle di-on/off berkali-kali
local tokens = {
	EXP = 0,
	NPCFARM = 0,
	PLAYERFARM = 0,
	Mash = 0
}

local function getBeamRemote()
	local moves = ReplicatedStorage:WaitForChild("Moves", 5)
	if not moves then return nil end
	local beams = moves:WaitForChild("Beams", 5)
	if not beams then return nil end
	return beams:WaitForChild("Remote", 5)
end

local function getKiRemote()
	local moves = ReplicatedStorage:WaitForChild("Moves", 5)
	if not moves then return nil end
	local ki = moves:WaitForChild("Ki", 5)
	if not ki then return nil end
	local kiBlast = ki:WaitForChild("KiBlast", 5)
	if not kiBlast then return nil end
	return kiBlast:WaitForChild("Remote", 5)
end

local function attack(targetModel, targetHRP)
	local character = LocalPlayer.Character
	if not character then return end
	local myHRP = character:FindFirstChild("HumanoidRootPart")
	if not myHRP or not targetHRP then return end

	local direction = (targetHRP.Position - myHRP.Position).Unit

	if _G.SelectedPower == "Ki Blast" then
		local remote = getKiRemote()
		if remote then
			remote:FireServer("Fire", direction, targetModel)
		end
	else
		local remote = getBeamRemote()
		if remote then
			remote:FireServer("Charge", Color3.new(1, 0, 0), "Kamehameha")
			remote:FireServer("Release", 100, Color3.new(1, 0, 0), direction)
		end
	end
end

local function hasPower()
	local character = LocalPlayer.Character
	if not character then return false end
	if character:FindFirstChild(_G.SelectedPower) then
		return true
	end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack and backpack:FindFirstChild(_G.SelectedPower) then
		return true
	end
	return false
end

local function EXP(token)
	local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	local hrp = character:WaitForChild("HumanoidRootPart", 5)
	if hrp then
		hrp.CFrame = CFrame.new(-94, 3, 45)
	end

	while _G.EXP and tokens.EXP == token do
		task.wait()
		character = LocalPlayer.Character
		if character and not character:FindFirstChild("Kamehameha") then
			local backpack = LocalPlayer:FindFirstChild("Backpack")
			local tool = backpack and backpack:FindFirstChild("Kamehameha")
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if tool and humanoid then
				humanoid:EquipTool(tool)
			end
		end
		if character and character:FindFirstChild("Kamehameha") then
			local remote = getBeamRemote()
			if remote then
				remote:FireServer("Charge", Color3.new(1, 0, 0), "Kamehameha")
			end
		end
	end
end

local function NPCFARM(token)
	while _G.NPCFARM and tokens.NPCFARM == token do
		task.wait(2)
		if hasPower() then
			local character = LocalPlayer.Character
			local myHRP = character and character:FindFirstChild("HumanoidRootPart")
			if myHRP then
				local target, targetHRP = nil, nil
				for _, v in pairs(workspace:GetDescendants()) do
					if v:IsA("Model") and v:GetAttribute("NPC") ~= nil and v:GetAttribute("PowerLevel") ~= nil then
						local hrp = v:FindFirstChild("HumanoidRootPart")
						local humanoid = v:FindFirstChildOfClass("Humanoid")
						if hrp and humanoid and humanoid.Health > 0 then
							local dist = (hrp.Position - myHRP.Position).Magnitude
							if dist < 500 then
								target, targetHRP = v, hrp
							end
						end
					end
				end
				if target and targetHRP then
					attack(target, targetHRP)
				end
			end
		end
	end
end

local function PLAYERFARM(token)
	while _G.PLAYERFARM and tokens.PLAYERFARM == token do
		task.wait(1)
		if hasPower() then
			local character = LocalPlayer.Character
			local myHRP = character and character:FindFirstChild("HumanoidRootPart")
			if myHRP then
				local target, targetHRP = nil, nil
				for _, player in pairs(Players:GetPlayers()) do
					if player ~= LocalPlayer and player.Character then
						local hrp = player.Character:FindFirstChild("HumanoidRootPart")
						local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
						if hrp and humanoid and humanoid.Health > 0 then
							local dist = (hrp.Position - myHRP.Position).Magnitude
							if dist < 500 then
								target, targetHRP = player.Character, hrp
							end
						end
					end
				end
				if target and targetHRP then
					attack(target, targetHRP)
				end
			end
		end
	end
end

local function Mash(token)
	while _G.Mash and tokens.Mash == token do
		task.wait()
		local remote = getBeamRemote()
		if remote then
			remote:FireServer("Mash")
		end
	end
end

-- ================= GUI RAYFIELD =================

local MainTab = Window:CreateTab("Main", 4483362458)
MainTab:CreateSection("Farm")

MainTab:CreateToggle({
	Name = "EXP FARM",
	CurrentValue = false,
	Flag = "EXP",
	Callback = function(Value)
		_G.EXP = Value
		print("EXP: ", Value)
		tokens.EXP = tokens.EXP + 1
		if Value then
			local token = tokens.EXP
			task.spawn(function()
				EXP(token)
			end)
		end
	end
})

MainTab:CreateDropdown({
	Name = "Select Power",
	Options = {"Kamehameha", "Ki Blast"},
	CurrentOption = {"Kamehameha"},
	MultipleOptions = false,
	Flag = "SelectedPower",
	Callback = function(Options)
		local value = Options
		if type(Options) == "table" then
			value = Options[1]
		end
		if value then
			_G.SelectedPower = value
			print("Selected Power:", value)
		end
	end
})

MainTab:CreateToggle({
	Name = "Kill Mobs",
	CurrentValue = false,
	Flag = "NPCFARM",
	Callback = function(Value)
		_G.NPCFARM = Value
		tokens.NPCFARM = tokens.NPCFARM + 1
		if Value then
			local token = tokens.NPCFARM
			task.spawn(function()
				NPCFARM(token)
			end)
		end
	end
})

MainTab:CreateToggle({
	Name = "Kill Player",
	CurrentValue = false,
	Flag = "PLAYERFARM",
	Callback = function(Value)
		_G.PLAYERFARM = Value
		tokens.PLAYERFARM = tokens.PLAYERFARM + 1
		if Value then
			local token = tokens.PLAYERFARM
			task.spawn(function()
				PLAYERFARM(token)
			end)
		end
	end
})

MainTab:CreateToggle({
	Name = "Auto Mash",
	CurrentValue = false,
	Flag = "Mash",
	Callback = function(Value)
		_G.Mash = Value
		print("Mash: ", Value)
		tokens.Mash = tokens.Mash + 1
		if Value then
			local token = tokens.Mash
			task.spawn(function()
				Mash(token)
			end)
		end
	end
})

MainTab:CreateSection("Movement")

MainTab:CreateSlider({
	Name = "TP Walk",
	Range = {1, 50},
	Increment = 1,
	Suffix = "",
	CurrentValue = 1,
	Flag = "tpwalk_speed",
	Callback = function(Value)
		tpwalk_speed = Value
	end
})

MainTab:CreateLabel("YouTube: Tora IsMe", 4483362458, Color3.fromRGB(255, 255, 255), false)

-- putuskan koneksi TP Walk lama kalau script di-execute ulang
if getgenv().KamehamehaTPWalk then
	getgenv().KamehamehaTPWalk:Disconnect()
end

getgenv().KamehamehaTPWalk = RunService.Heartbeat:Connect(function(delta)
	if tpwalk_speed <= 1 then return end
	local character = LocalPlayer.Character
	if not character then return end
	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if humanoid and humanoid.Parent and humanoid.MoveDirection.Magnitude > 0 then
		character:TranslateBy(humanoid.MoveDirection * tpwalk_speed * delta * 10)
	end
end)

Rayfield:Notify({
	Title = "Kamehameha Sim",
	Content = "Script berhasil dimuat",
	Duration = 5,
	Image = 4483362458
})
