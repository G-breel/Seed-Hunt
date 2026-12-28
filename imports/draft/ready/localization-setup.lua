--!strict
-- imports/draft/ready/localization-setup.lua
-- CC-1g: Execute-once Studio script untuk membuat LocalizationTable dari ReplicatedStorage.Shared.LocalizationEntries,
-- plus instruksi wiring ke src/shared/Strings.lua.

-- ============================================================================
-- BAGIAN 1: Execute-once Studio Script (datamodel_type = "Edit")
-- ============================================================================
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local shared = ReplicatedStorage:WaitForChild("Shared")
local LocalizationEntries = require(shared:WaitForChild("LocalizationEntries")) :: any

local TABLE_NAME = "SeedHuntLocalization"
local tableInst = LocalizationService:FindFirstChild(TABLE_NAME)
if not tableInst then
	local created = Instance.new("LocalizationTable")
	created.Name = TABLE_NAME
	created.SourceLocaleId = "en"
	created.Parent = LocalizationService
	tableInst = created
end

assert(tableInst and tableInst:IsA("LocalizationTable"), "SeedHuntLocalization must be a LocalizationTable")
LocalizationEntries.applyToTable(tableInst)
ChangeHistoryService:SetWaypoint("Populate SeedHuntLocalization table")
print(string.format("[LocalizationSetup] Populated %d entries into %s", #LocalizationEntries.Entries, TABLE_NAME))

-- ============================================================================
-- BAGIAN 2: Instruksi Wiring di src/shared/Strings.lua (Client & Server)
-- ============================================================================
-- Existing `Strings.lua` memakai `tables.id` & `tables.en` sebagai fallback cepat.
-- Untuk membaca entry baru dari `LocalizationEntries` / `LocalizationTable`:
--[[
local LocalizationService = game:GetService("LocalizationService")
local LocalizationEntries = require(script.Parent.LocalizationEntries)

-- Bangun lookup fallback dari LocalizationEntries untuk key yang belum ada di `tables`:
local extraByLocale: { id: { [string]: string }, en: { [string]: string } } = { id = {}, en = {} }
for _, entry in LocalizationEntries.Entries do
	extraByLocale.en[entry.Key] = entry.Source
	extraByLocale.id[entry.Key] = entry.id
end

-- Catatan dari GPT-PF (chatgpt-proofread-20261228.md):
-- 71 entry (ach_* & on_*) di LocalizationEntries.Entries saat ini masih memakai teks ID di field `Source`.
-- Sinkronkan teks EN dari imports/chatgpt-localization-table.csv sebelum mengaktifkan Translator cloud.
-- Di Strings.t(key, ...):
--   1. Cek `tables[lang][key]` dulu (format `%s`/`%d` via string.format)
--   2. Fallback ke `extraByLocale[lang][key]` (format `{var}` bila perlu atau ganti placeholder saat integrasi)
--   3. Opsional client: `local translator = LocalizationService:GetTranslatorForPlayerAsync(Players.LocalPlayer)`
--      lalu `translator:FormatByKey(key, args)` untuk teks non-printf.
]]
