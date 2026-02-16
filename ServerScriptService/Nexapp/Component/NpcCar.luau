local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ServerScriptService = game:GetService("ServerScriptService")
local ComponentBase = require(ReplicatedFirst.Nexsys.Common.Component.ComponentBase)
local CollectionService = game:GetService("CollectionService")

--- @class NpcCar : ComponentBase
local NpcCar = {}
NpcCar.__index = NpcCar
setmetatable(NpcCar, ComponentBase)

local speed = 40

----------------------------------------------------------------------------------------------------
-- Private Method
----------------------------------------------------------------------------------------------------
local function getIntersectionPositions()
	local positions = {}
	for _, node in ipairs(CollectionService:GetTagged("CrossRoad")) do
		if node:IsA("BasePart") then table.insert(positions, node.Position) end
	end
	return positions
end

-- 特定の方向で「最も近い」交差点を探す関数
local function getClosestInDirection(current, positions, directionVec, excludePos)
	local closest = nil
	local minDist = math.huge

	for _, p in ipairs(positions) do
		-- 自分自身と除外対象（今来た道）は無視
		if (p - current).Magnitude < 2 or (excludePos and (p - excludePos).Magnitude < 2) then 
			continue 
		end

		-- 現在地からその交差点へのベクトル
		local toP = p - current
		local dist = toP.Magnitude

		-- 向きが一致しているか（ドット積で判定）かつ、同じライン上（XかZが一致）か
		-- 0.9以上の近似値で「ほぼ同じ方向」とみなす
		if toP.Unit:Dot(directionVec) > 0.9 then
			if dist < minDist then
				minDist = dist
				closest = p
			end
		end
	end
	return closest
end

local function Start(self, ins: Model)
	local car = ins
	local intersectionPositions = getIntersectionPositions()
	local lastPos = nil
	task.wait(math.random(5, 15))
	local currentPos = intersectionPositions[math.random(1, #intersectionPositions)]
    car:PivotTo(CFrame.new(currentPos))
	
	while true do
		local candidates = {}
		-- 現在の進行方向を計算（初回は適当な方向か、前方ベクトル）
		local currentMoveDir = lastPos and (currentPos - lastPos).Unit or car:GetPivot().LookVector

		for _, p in ipairs(intersectionPositions) do
			local toCandidate = p - currentPos
			local dist = toCandidate.Magnitude

			-- 1. 近すぎる（自分自身）は無視
			if dist < 2 then continue end

			-- 2. 進行方向との角度をチェック（ドット積）
			-- currentMoveDir と toCandidate.Unit のドット積が -0.5 より小さければ「背後」とみなす
			-- (真後ろなら -1.0、真横なら 0、正面なら 1.0)
			local dot = currentMoveDir:Dot(toCandidate.Unit)
			if dot < -0.1 then 
				-- 背後にある候補はすべて無視（これで延長線上のUターンも防げる）
				continue 
			end

			-- 3. 碁盤の目判定（同じライン上か）
			local isSameX = math.abs(p.X - currentPos.X) < 2
			local isSameZ = math.abs(p.Z - currentPos.Z) < 2

			if isSameX or isSameZ then
				table.insert(candidates, p)
			end
		end

		-- 4. 候補の中から「各方向で一番近いもの」に絞り込む（ジャンプ防止）
		local finalCandidates = {}
		local dirs = {Vector3.new(1,0,0), Vector3.new(-1,0,0), Vector3.new(0,0,1), Vector3.new(0,0,-1)}

		for _, d in ipairs(dirs) do
			local bestDist = math.huge
			local bestP = nil
			for _, c in ipairs(candidates) do
				local toC = (c - currentPos)
				if toC.Unit:Dot(d) > 0.9 then -- 方向が一致
					if toC.Magnitude < bestDist then
						bestDist = toC.Magnitude
						bestP = c
					end
				end
			end
			if bestP then table.insert(finalCandidates, bestP) end
		end

		-- 5. 移動先を決定
		local target = nil
		if #finalCandidates > 0 then
			target = finalCandidates[math.random(1, #finalCandidates)]
		elseif lastPos then
			target = lastPos -- 行き止まりなら仕方なくUターン
		end

		if target then
			local startCFrame = CFrame.lookAt(currentPos, target)
			local distance = (target - currentPos).Magnitude
			local duration = distance / speed
			local startTime = tick()

			while tick() - startTime < duration do
				local alpha = math.min((tick() - startTime) / duration, 1)
				car:PivotTo(CFrame.new(currentPos:Lerp(target, alpha)) * startCFrame.Rotation)
				task.wait()
			end

			lastPos = currentPos
			currentPos = target

		else
			task.wait(1)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Public Method
----------------------------------------------------------------------------------------------------

function NpcCar.new(...)
	local self = setmetatable(ComponentBase.new(...), NpcCar)
	NpcCar.Init(self, ...)
	return self
end

function NpcCar:Init(ins : Model)
	-- warn("NpcCar:Init")
	
	-- 3. 初期位置をランダムに選んでワープ
	Start(self, ins)
	
end

----------------------------------------------------------------------------------------------------
-- 

return NpcCar