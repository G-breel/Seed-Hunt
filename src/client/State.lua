--!strict
-- State klien: snapshot dari server, bibit terpilih, dan toast. Hanya untuk tampilan.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = Remotes:WaitForChild("State") :: RemoteEvent
local getState = Remotes:WaitForChild("GetState") :: RemoteFunction

local player = Players.LocalPlayer

local State = {}
State.changed = Instance.new("BindableEvent")
State.notify = Instance.new("BindableEvent")

local snapshot: any = nil
local chosen: string? = nil

function State.get(): any
	return snapshot
end

-- Pilihan pemain selama masih punya stoknya, kalau tidak bibit pertama yang dimiliki menurut Order.
function State.selected(): string?
	if not snapshot then
		return nil
	end
	if chosen and (snapshot.seeds[chosen] or 0) > 0 then
		return chosen
	end
	for _, id in Config.Order do
		if (snapshot.seeds[id] or 0) > 0 then
			return id
		end
	end
	return nil
end

function State.setSelected(id: string)
	if chosen ~= id then
		chosen = id
		State.changed:Fire()
	end
end

function State.toast(key: string, ...: any)
	State.notify:Fire(key, ...)
end

function State.lahan(): Model?
	local n = player:GetAttribute("lahan")
	if typeof(n) ~= "number" then
		return nil
	end
	local model = workspace:FindFirstChild("Lahan" .. n)
	return if model and model:IsA("Model") then model else nil
end

stateEvent.OnClientEvent:Connect(function(snap: any, notice: string?)
	snapshot = snap
	State.changed:Fire()
	if notice then
		State.toast("notice_" .. notice)
	end
end)

task.spawn(function()
	while not snapshot do
		local ok, result = pcall(function()
			return getState:InvokeServer()
		end)
		if ok and type(result) == "table" then
			if not snapshot then
				snapshot = result
				State.changed:Fire()
			end
		else
			task.wait(1)
		end
	end
end)

return State
