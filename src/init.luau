local RunService = game:GetService("RunService")
local Signal = require(script.Parent.Packages.Signal)
local Trove = require(script.Parent.Packages.Trove)

local module = {}
local Timer = {}
Timer.__index = Timer

function module.new(time)
	local self = setmetatable({}, Timer)

	self.Time = time
	self.Threshold = 0
	self.Done = Signal.new()
	self.Loop = Signal.new()
	self.Trove = Trove.new()
	self.RuntimeTrove = Trove.new()
	self.CurrentValue = nil
	self.CurrentThreshold = 0
	self.Started = false

	self.Trove:Add(self.Done)
	self.Trove:Add(self.Loop)

	if time == nil then
		self.Time = math.huge
	end

	return self
end

function Timer:Resume()
	if self.Started then
		return
	end

	self.Started = true

	local function decrease(delta)
		if self.Time == 0 then
			return
		end

		if self.Threshold > 0 then
			self.CurrentThreshold += delta

			while self.CurrentThreshold >= self.Threshold do
				self.CurrentThreshold -= self.Threshold
				self.Loop:Fire()
			end
		end

		self.Time -= delta

		if self.CurrentValue ~= nil then
			self.CurrentValue.Value = self.Time
		end

		if self.Time <= 0 then
			self.Time = 0
			self.Started = false
			self.RuntimeTrove:Clean()
			task.defer(function()
				self.Done:Fire()
			end)
		end
	end

	self.RuntimeTrove:Add(RunService.Heartbeat:Connect(function(delta: number)
		decrease(delta)
	end))
end

function Timer:Pause()
	self.RuntimeTrove:Clean()
	self.Started = false
end

function Timer:Destroy()
	self.RuntimeTrove:Destroy()
	self.Trove:Destroy()
end

function Timer:BindToValue(value: NumberValue)
	assert(value:IsA("NumberValue"))

	self.CurrentValue = value
	value.Value = self.Time
end

function Timer:Reset(time)
	self.Time = time
	self.CurrentThreshold = 0

	if self.CurrentValue then
		self.CurrentValue.Value = time
	end
end

function Timer:UnbindFromValue()
	self.CurrentValue = nil
end

function Timer:GetRemainingTime()
	return self.Time
end

function Timer:IsRunning()
	return self.Started
end

return module
