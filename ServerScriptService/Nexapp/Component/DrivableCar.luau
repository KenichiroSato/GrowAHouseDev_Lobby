local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ComponentBase = require(ReplicatedFirst.Nexsys.Common.Component.ComponentBase)
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

--- @class DrivableCar : ComponentBase
local DrivableCar = {}
DrivableCar.__index = DrivableCar
setmetatable(DrivableCar, ComponentBase)

local speed = 40

----------------------------------------------------------------------------------------------------
-- Private Method
----------------------------------------------------------------------------------------------------




local function Start(self, ins: Model)
	local car = ins
	local stats = car.Configurations
	local Raycast = require(ReplicatedStorage.Script.RaycastModule)

	local mass = 0

	for i, v in pairs(car:GetChildren()) do
		if v:IsA("BasePart") then
			mass = mass + (v:GetMass() * 196.2)
		end
	end

	local bodyPosition = car.Chassis.BodyPosition
	local bodyGyro = car.Chassis.BodyGyro

	--local bodyPosition = Instance.new("BodyPosition", car.Chassis)
	--bodyPosition.MaxForce = Vector3.new()
	--local bodyGyro = Instance.new("BodyGyro", car.Chassis)
	--bodyGyro.MaxTorque = Vector3.new()

	local function UpdateThruster(thruster)
		-- Raycasting
		local hit, position = Raycast.new(thruster.Position, thruster.CFrame:vectorToWorldSpace(Vector3.new(0, -1, 0)) * stats.Height.Value) --game.Workspace:FindPartOnRay(ray, car)
		local thrusterHeight = (position - thruster.Position).magnitude

		-- Wheel
		local wheelWeld = thruster:FindFirstChild("WheelWeld")
		wheelWeld.C0 = CFrame.new(0, -math.min(thrusterHeight, stats.Height.Value * 0.8) + (self.tire.Size.Y / 2), 0)
		-- Wheel turning
		local offset = car.Chassis.CFrame:inverse() * thruster.CFrame
		local speed = car.Chassis.CFrame:vectorToObjectSpace(car.Chassis.Velocity)
		if offset.Z < 0 then
			local direction = 1
			if speed.Z > 0 then
				direction = -1
			end
			wheelWeld.C0 = wheelWeld.C0 * CFrame.Angles(0, (car.Chassis.RotVelocity.Y / 2) * direction, 0)
		end

		-- Particles
		--[[
		if hit and thruster.Velocity.magnitude >= 5 then
			wheelWeld.Part1.ParticleEmitter.Enabled = true
		else
			wheelWeld.Part1.ParticleEmitter.Enabled = false
		end
		]]
	end

	car.DriveSeat.Changed:connect(function(property)
		if property == "Occupant" then
			local isOccupant = car.DriveSeat.Occupant
			self.floating.CanCollide = not isOccupant
			self.floating.CanQuery = not isOccupant
			if isOccupant then
				car.EngineBlock.Running.Pitch = 1
				car.EngineBlock.Running:Play()
				local player = game.Players:GetPlayerFromCharacter(car.DriveSeat.Occupant.Parent)
				if player then
					car.DriveSeat:SetNetworkOwner(player)
					local localCarScript = ReplicatedStorage.Script.LocalCarScript:Clone()
					localCarScript.Parent = player.PlayerGui
					localCarScript.Car.Value = car
					localCarScript.Disabled = false
				end
			else
				car.EngineBlock.Running:Stop()
			end
		end
	end)
--[[
	RunService.Stepped:Connect(function()
		for i, part in pairs(car:GetChildren()) do
			if part.Name == "Thruster" then
				UpdateThruster(part)
			end
		end
		if car.DriveSeat.Occupant then
			local ratio = car.DriveSeat.Velocity.magnitude / stats.Speed.Value
			car.EngineBlock.Running.Pitch = 1 + ratio / 4
			bodyPosition.MaxForce = Vector3.new()
			bodyGyro.MaxTorque = Vector3.new()
		else
			local hit, position, normal = Raycast.new(car.Chassis.Position, car.Chassis.CFrame:vectorToWorldSpace(Vector3.new(0, -1, 0)) * stats.Height.Value)
			if hit and hit.CanCollide then
				bodyPosition.MaxForce = Vector3.new(mass / 5, math.huge, mass / 5)
				bodyPosition.Position = (CFrame.new(position, position + normal) * CFrame.new(0, 0, -stats.Height.Value + 0.5)).p
				bodyGyro.MaxTorque = Vector3.new(math.huge, 0, math.huge)
				bodyGyro.CFrame = CFrame.new(position, position + normal) * CFrame.Angles(-math.pi/2, 0, 0)
			else
				bodyPosition.MaxForce = Vector3.new()
				bodyGyro.MaxTorque = Vector3.new()
			end
		end
	end)
]]
end

----------------------------------------------------------------------------------------------------
-- Public Method
----------------------------------------------------------------------------------------------------

function DrivableCar.new(...)
	local self = setmetatable(ComponentBase.new(...), DrivableCar)
	DrivableCar.Init(self, ...)
	return self
end

function DrivableCar:Init(ins : Model)
	-- warn("DrivableCar:Init")
	task.wait(3)
	self.tire = ins:FindFirstChild("FrontLeftTire", true)
	self.floating = ins:FindFirstChild("Floating", true)
	local Chassis = ins:FindFirstChild("Chassis", true)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Drive"
	prompt.ObjectText = "Car"
	prompt.RequiresLineOfSight = false	
	prompt.MaxActivationDistance = 15
	prompt.Parent = Chassis

	prompt.Triggered:Connect(function(player)
		if player.Character and player.Character:FindFirstChild("Humanoid") then
			ins.DriveSeat:Sit(player.Character.Humanoid)
		end
	end)

	local initialPivot = ins:GetPivot()
	local activeResetTask = nil

	local function resetCar()
		if activeResetTask then
			task.cancel(activeResetTask)
			activeResetTask = nil
		end
		
		activeResetTask = task.delay(10, function()
			if not ins.DriveSeat.Occupant then
				ins.DriveSeat:PivotTo(initialPivot)
				if ins.PrimaryPart then
					ins.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
					ins.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
				end
			end
			activeResetTask = nil
		end)
	end

	local currentDriver = nil

	ins.DriveSeat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = ins.DriveSeat.Occupant
		prompt.Enabled = not occupant

		if occupant then
			currentDriver = occupant.Parent
			if activeResetTask then
				task.cancel(activeResetTask)
				activeResetTask = nil
			end
		else
			if currentDriver then
				local exitCFrame = ins.DriveSeat:GetPivot() * CFrame.new(10, 0, 0)
				currentDriver:PivotTo(exitCFrame)
				currentDriver = nil
			end
			resetCar()
		end
	end)
	-- 3. 初期位置をランダムに選んでワープ
	Start(self, ins)

end

----------------------------------------------------------------------------------------------------
-- 

return DrivableCar