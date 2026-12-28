--!strict
-- CC-1m: Execute-once Studio script untuk mengaktifkan StreamingEnabled, set Persistent, dan cek budget part <= 3000.

workspace.StreamingEnabled = true
workspace.StreamingMinRadius = 128
workspace.StreamingTargetRadius = 256

-- Set Persistent pada Lahan1-6, Toko, dan Lapak
for i = 1, 6 do
	local lahan = workspace:FindFirstChild("Lahan" .. i)
	if lahan and lahan:IsA("Model") then
		lahan.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end
end

local map = workspace:FindFirstChild("Map")
if map then
	for _, name in { "Toko", "Lapak" } do
		local model = map:FindFirstChild(name)
		if model and model:IsA("Model") then
			model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		end
	end
end

-- Hitung total BasePart di Workspace (budget target <= 3000)
local totalParts = 0
for _, desc in workspace:GetDescendants() do
	if desc:IsA("BasePart") then
		totalParts += 1
	end
end

print("Total parts:", totalParts, if totalParts > 3000 then "⚠️ BUDGET EXCEEDED" else "✅ OK")

for i = 1, 6 do
	local lahan = workspace:FindFirstChild("Lahan" .. i)
	if lahan then
		local lp = 0
		for _, d in lahan:GetDescendants() do
			if d:IsA("BasePart") then
				lp += 1
			end
		end
		print(string.format("  Lahan%d parts: %d", i, lp))
	end
end
