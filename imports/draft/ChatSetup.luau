--!strict
-- imports/draft/ChatSetup.luau
-- Draft setup TextChatService modern + custom commands (/trade, /gift) + TextService filter (AG-D22).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { RemoteRegistry }
-- [/AG-T8]

export type CommandHandler = (player: Player, args: { string }) -> ()

local ChatSetup = {}

local commandHandlers: { [string]: CommandHandler } = {}
local commandsRegistered = false

local function parseArgs(unfilteredText: string): { string }
	local words: { string } = {}
	for word in string.gmatch(unfilteredText, "%S+") do
		table.insert(words, word)
	end
	if #words > 0 then
		table.remove(words, 1) -- buang "/command"
	end
	return words
end

function ChatSetup.setCommandHandler(commandName: string, fn: CommandHandler): ()
	commandHandlers[commandName] = fn
end

function ChatSetup.registerCommands(): ()
	if commandsRegistered then
		return
	end
	commandsRegistered = true

	local defs = {
		{ name = "SeedHuntTradeCommand", primary = "/trade", secondary = "/tukar", key = "trade" },
		{ name = "SeedHuntGiftCommand", primary = "/gift", secondary = "/kirim", key = "gift" },
	}

	for _, def in defs do
		local existing = TextChatService:FindFirstChild(def.name)
		local cmd: TextChatCommand
		if existing and existing:IsA("TextChatCommand") then
			cmd = existing
		else
			cmd = Instance.new("TextChatCommand")
			cmd.Name = def.name
			cmd.PrimaryAlias = def.primary
			cmd.SecondaryAlias = def.secondary
			cmd.Parent = TextChatService
		end

		cmd.Triggered:Connect(function(textSource, unfilteredText)
			local userId = textSource.UserId
			local player = game:GetService("Players"):GetPlayerByUserId(userId)
			if not player then
				return
			end
			local handler = commandHandlers[def.key]
			if handler then
				handler(player, parseArgs(unfilteredText))
			end
		end)
	end
end

function ChatSetup.filterMessage(text: string, fromUserId: number, toUserId: number?): string
	if text == "" then
		return ""
	end
	local ok, result = pcall(function()
		local filterResult = TextService:FilterStringAsync(text, fromUserId, Enum.TextFilterContext.PublicChat)
		if toUserId then
			return filterResult:GetChatForUserAsync(toUserId)
		end
		return filterResult:GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(result) == "string" then
		return result
	end
	return string.rep("#", math.min(#text, 12))
end

function ChatSetup.setupChat(): ()
	TextChatService.ChatVersion = Enum.ChatVersion.TextChatService
	ChatSetup.registerCommands()
end

do
	local parsed = parseArgs("/trade   Budi   Wortel")
	assert(#parsed == 2 and parsed[1] == "Budi" and parsed[2] == "Wortel", "Command arg parsing failed")
end

return ChatSetup
