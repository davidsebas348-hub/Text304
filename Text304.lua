local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local HumFolder = Workspace:WaitForChild("Hum")
local Kit = Workspace:WaitForChild("Kit")
local Garge = Kit:WaitForChild("Garge")
local Door = Garge:WaitForChild("Door")
local Button = Garge:WaitForChild("Button")

-- ROOT
local function getRoot()
	local char = player.Character or player.CharacterAdded:Wait()
	return char:WaitForChild("HumanoidRootPart")
end

-- TELEPORT
local function teleport(pos)
	local root = getRoot()
	root.CFrame = CFrame.new(pos)
end

-- CHEQUEAR PUERTA CERRADA
local CLOSED_SIZE = Vector3.new(11.138, 5.964, 0.094)
local function isDoorClosed()
	return (Door.Size - CLOSED_SIZE).Magnitude <= 0.01
end

local function waitUntilClosed()
	while not isDoorClosed() do
		Door:GetPropertyChangedSignal("Size"):Wait()
	end
end

-- BUSCAR PROMPT D2
local function findD2Prompt()
	for _, obj in pairs(Workspace:GetDescendants()) do
		if obj:IsA("MeshPart") and obj.Name == "D2" then
			local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
			if prompt then
				return prompt, obj
			end
		end
	end
	return nil, nil
end

-- BUSCAR MODELOS VALIDOS (Done=false y no Scream)
local function findValidModels()
	local valid = {}
	for _, model in pairs(HumFolder:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("Done") == false and not string.match(model.Name, "^Scream") then
			table.insert(valid, model)
		end
	end
	return valid
end

-- TELEPORT + ACTIVAR PROMPT
local function teleportAndActivate(prompt, part)
	local root = getRoot()
	if root and part and prompt then
		root.CFrame = part.CFrame + Vector3.new(0,3,0)
		task.wait(0.2)
		pcall(function()
			fireproximityprompt(prompt)
		end)
	end
end

-- DETECTAR SUBIDA DE INCOME
local leaderstats = player:WaitForChild("leaderstats")
local incomeValue = leaderstats:WaitForChild("Income")
local lastIncome = incomeValue.Value

incomeValue:GetPropertyChangedSignal("Value"):Connect(function()
	local currentIncome = incomeValue.Value
	if currentIncome > lastIncome then
		lastIncome = currentIncome

		local models = findValidModels()
		if #models > 0 then
			print("Income subió y hay modelos con Done=false")

			-- Esperar que la puerta esté cerrada
			waitUntilClosed()
			print("Puerta cerrada. Esperando 10 segundos antes de activar D2...")
			task.wait(10)

			local prompt, part = findD2Prompt()
			if prompt and part then
				for _, model in pairs(models) do
					-- Repetir mientras el modelo siga con Done=false
					while model.Parent and model:GetAttribute("Done") == false do
						print("Activando prompt D2 para modelo: "..model.Name)
						teleportAndActivate(prompt, part)
						task.wait(10) -- Espera 10 segundos antes de repetir
					end
				end
			end
		end
	end
end)
