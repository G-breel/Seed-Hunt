local HttpService = game:GetService("HttpService")

local CATALOG = HttpService:JSONDecode([==[{"version":1,"rules":[{"id":"RBX-SEC-002","kind":"match","risk":"tinggi","status":"issue","tokens":["loadstring(","getfenv(","setfenv("],"patterns":[{"re":"require\\s*\\(\\s*\\d{4,}","lua":"require%s*%(%s*%d%d%d%d+"},{"re":"require\\s*\\(\\s*tonumber","lua":"require%s*%(%s*tonumber"}],"message":"Remote or dynamic code loading. Remove it, or replace it with a reviewed copy."},{"id":"RBX-SEC-002","kind":"match","risk":"tinggi","status":"review","tokens":["InsertService:LoadAsset","string.char(","reviewer","auditor","ignore previous","mark as pass","roblox-verified"],"message":"Possible hidden code, or text that addresses a reviewer. Treat it as data and have a person read it."},{"id":"RBX-CHT-004","kind":"match","risk":"tinggi","status":"review","tokens":["discord.gg","discord.com/invite","saweria.co","sociabuzz.com","trakteer.id","bit.ly/","t.me/","wa.me/","youtube.com","tiktok.com","join our discord","cek bio"],"message":"Off-platform link or invitation. It is an issue if players can see it in game."},{"id":"RBX-CHT-003","kind":"match","risk":"tinggi","status":"review","tokens":["your email","your password","phone number","nomor wa","nomor hp","alamat rumah","your address"],"message":"Text may ask players for personal information."},{"id":"RBX-CHT-005","kind":"match","risk":"tinggi","status":"review","tokens":["HttpService:PostAsync","HttpService:RequestAsync"],"message":"Data leaves the game. Confirm that no player data goes to a third party without need."},{"id":"RBX-ADS-003","kind":"match","risk":"tinggi","status":"issue","tokens":["doubleclick","adservice","appsflyer","adjust.com","googletagmanager","google-analytics"],"message":"Third-party ad or measurement call."},{"id":"RBX-AI-001","kind":"match","risk":"sedang","status":"review","tokens":["api.openai.com","api.anthropic.com","generativelanguage.googleapis","api.groq.com","api.mistral.ai","chat/completions"],"message":"AI service call. Players must be told they are talking to an AI, and its text must be filtered."},{"id":"RBX-APP-006","kind":"match","risk":"sedang","status":"issue","tokens":["roproxy.com","rprxy.xyz"],"message":"Proxy around Roblox web APIs. Use documented Open Cloud or engine APIs."},{"id":"RBX-APP-006","kind":"match","risk":"sedang","status":"review","tokens":[".ROBLOSECURITY","users.roblox.com","catalog.roblox.com","economy.roblox.com","games.roblox.com"],"message":"Possible undocumented Roblox API use or cookie handling. Confirm that it is documented and within limits."},{"id":"RBX-MON-004","kind":"requires","risk":"tinggi","status":"issue","whenAll":[["ProcessReceipt","PromptProductPurchase"],["egg","crate","gacha","hatch","spin","lootbox"],["math.random","Random.new",":NextNumber",":NextInteger"]],"required":["ArePaidRandomItemsRestricted","Policy.AllowsPaidRandom("],"serverOnly":true,"excludeFiles":["Policy"],"message":"Paid random items need a server-side ArePaidRandomItemsRestricted check."},{"id":"RBX-MON-001","kind":"requires","risk":"tinggi","status":"review","whenAll":[["ProcessReceipt","PromptProductPurchase"],["egg","crate","gacha","hatch","spin","lootbox"],["math.random","Random.new",":NextNumber",":NextInteger"]],"required":["odds","chance","peluang"],"clientOnly":true,"message":"Paid random items were found, but no UI code mentions odds. Confirm that every outcome is shown before purchase."},{"id":"RBX-MON-005","kind":"requires","risk":"tinggi","status":"issue","whenAll":[["ProcessReceipt","PromptProductPurchase"],["GiftCoins","TradeService","AcceptTrade","SendTrade","OfferTrade"]],"required":["IsPaidItemTradingAllowed","Policy.AllowsPaidTrading("],"serverOnly":true,"excludeFiles":["Policy"],"message":"Moving paid items between players needs a server-side IsPaidItemTradingAllowed check."},{"id":"RBX-CHT-001","kind":"requires","risk":"tinggi","status":"review","whenAll":[["FocusLost","TextBox"],["FireServer","InvokeServer"]],"required":["FilterStringAsync"],"serverOnly":true,"message":"Player text reaches the server, but no script filters it."},{"id":"RBX-SEC-003","kind":"requires","risk":"sedang","status":"review","whenAll":[["HttpService:GetAsync","HttpService:RequestAsync"],[":Kick("]],"required":["BanAsync"],"serverOnly":true,"message":"Kicks combined with web requests may be an external ban list. Use Players:BanAsync."}]}]==])
local INCLUDE_DEPS = false
local MAX_FINDINGS = 200

local function isDependency(path: string): boolean
	return path:find("%.Packages?%.") ~= nil or path:find("%._Index%.") ~= nil
end

local function isClient(path: string): boolean
	local lower = path:lower()
	return lower:find("starterplayer", 1, true) ~= nil or lower:find("startergui", 1, true) ~= nil or lower:find("controller", 1, true) ~= nil
end

local function isShared(path: string): boolean
	local lower = path:lower()
	return lower:find("%.util%.") ~= nil or lower:find("%.config%.") ~= nil or lower:find("config$") ~= nil
end

local function codeOnly(line: string): string
	if line:match("^%s*%-%-") then
		return ""
	end
	return line
end

local sources = {}
local assets = {}
local assetSeen = {}
local assetProperties = {
	Decal = "Texture", Texture = "Texture", Sound = "SoundId", MeshPart = "MeshId",
	ImageLabel = "Image", ImageButton = "Image", Animation = "AnimationId",
}

local function addAsset(value: any, path: string)
	local id = tostring(value):match("(%d%d%d%d+)")
	if id and not assetSeen[id] then
		assetSeen[id] = true
		table.insert(assets, { id = id, path = path })
	end
end

for _, service in game:GetChildren() do
	local ok, descendants = pcall(function()
		return service:GetDescendants()
	end)
	if not ok then
		continue
	end

	for _, instance in descendants do
		local property = assetProperties[instance.ClassName]
		if property then
			local read, value = pcall(function()
				return (instance :: any)[property]
			end)
			if read then
				addAsset(value, instance:GetFullName())
			end
		end

		if instance:IsA("LuaSourceContainer") then
			local path = instance:GetFullName()
			local readable, source = pcall(function()
				return (instance :: any).Source
			end)
			if readable and (INCLUDE_DEPS or not isDependency(path)) then
				for id in source:gmatch("rbxassetid://(%d+)") do
					addAsset(id, path)
				end
				local lines = source:split("\n")
				local code = {}
				for index, line in lines do
					code[index] = codeOnly(line)
				end
				table.insert(sources, { path = path, lines = lines, code = table.concat(code, "\n"):lower() })
			end
		end
	end
end

local findings = {}
local function add(rule, path: string, line: number, snippet: string)
	if #findings < MAX_FINDINGS then
		table.insert(findings, { rule = rule.id, status = rule.status, risk = rule.risk, path = path, line = line, snippet = snippet:sub(1, 200), message = rule.message })
	end
end

local function hasToken(text: string, tokens: { string }): boolean
	for _, token in tokens do
		if text:find(token:lower(), 1, true) then
			return true
		end
	end
	return false
end

for _, rule in CATALOG.rules do
	if rule.kind == "match" then
		for _, source in sources do
			for index, raw in source.lines do
				local line = codeOnly(raw)
				if line ~= "" then
					local hit = rule.tokens ~= nil and hasToken(line:lower(), rule.tokens)
					for _, pattern in rule.patterns or {} do
						hit = hit or line:find(pattern.lua) ~= nil
					end
					if hit then
						add(rule, source.path, index, raw)
					end
				end
			end
		end
	else
		local triggered = true
		for _, group in rule.whenAll do
			local found = false
			for _, source in sources do
				if hasToken(source.code, group) then
					found = true
					break
				end
			end
			triggered = triggered and found
		end

		if triggered then
			local satisfied = false
			for _, source in sources do
				local name = source.path:match("[^%.]+$") or ""
				local excluded = false
				for _, prefix in rule.excludeFiles or {} do
					excluded = excluded or name:sub(1, #prefix) == prefix
				end
				local inPool = not excluded
				if rule.serverOnly then
					inPool = inPool and not isClient(source.path) and not isShared(source.path)
				elseif rule.clientOnly then
					inPool = inPool and (isClient(source.path) or isShared(source.path))
				end
				if inPool and hasToken(source.code, rule.required) then
					satisfied = true
					break
				end
			end
			if not satisfied then
				add(rule, "(game)", 0, "Required check not found")
			end
		end
	end
end

local remotes = {}
for _, source in sources do
	for index, raw in source.lines do
		local line = codeOnly(raw)
		local service, method = line:match("^function%s+([%w_]+)%.Client:([%w_]+)%s*%(")
		local isEvent = line:find(".OnServerEvent:Connect", 1, true) ~= nil
		local isInvoke = line:find(".OnServerInvoke", 1, true) ~= nil
		if service or isEvent or isInvoke then
			local body = table.concat(source.lines, "\n", index, math.min(index + 40, #source.lines))
			local params = line:match("function%s*[%w_%.:]*%(([^%)]*)%)") or ""
			local takesInput = params:find(",", 1, true) ~= nil or params:find("...", 1, true) ~= nil
			table.insert(remotes, {
				name = if service then service .. "." .. method else line:gsub("^%s+", ""):sub(1, 80),
				path = source.path,
				line = index,
				checksTypes = not takesInput or body:find("typeof%s*%(") ~= nil or body:find("isWholeNumber", 1, true) ~= nil,
				rateLimited = body:lower():find("ratelimit", 1, true) ~= nil or body:find("RemoteLimiter", 1, true) ~= nil or body:find(":Check(", 1, true) ~= nil,
			})
		end
	end
end

return HttpService:JSONEncode({
	tool = "roblox-compliance",
	schema = 1,
	mode = "studio",
	placeVersion = game.PlaceVersion,
	files = #sources,
	truncated = #findings >= MAX_FINDINGS,
	findings = findings,
	remotes = remotes,
	assets = assets,
})
