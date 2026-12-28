--!strict
-- imports/draft/ready/config-rarity-patch.lua
-- CC-1f: Diff instructions untuk menyambungkan Config.lua dengan SeedRarity.lua (filter rarity saat stocking & roll rarity panen).
-- Catatan: `src/shared/Config.lua` SUDAH memiliki field `rarity = "Biasa" | "Langka" | "Epik" | "Legenda"` di Config.Seeds
-- dan Config.RarityColor. Yang belum tersambung adalah integrasi `SeedRarity.lua` + filter rarity pada stok toko.

-- ============================================================================
-- 1) src/shared/Config.lua — Tambah Filter Rarity di StockFor & Helper Rarity
-- ============================================================================
-- Di `src/shared/Config.lua` setelah `Config.StockFor(window)` (baris ~189):
--[[
-- Filter daftar bibit di toko berdasarkan tier rarity (untuk tab toko atau rotasi bertier).
function Config.StockForRarity(window: number, rarityFilter: string?): { { id: string, stock: number, rarity: string } }
	local stocks = Config.StockFor(window)
	local out = {}
	for _, id in Config.Order do
		local seed = Config.Seeds[id]
		if not rarityFilter or seed.rarity == rarityFilter then
			table.insert(out, {
				id = id,
				stock = stocks[id] or 0,
				rarity = seed.rarity,
			})
		end
	end
	return out
end

function Config.SeedsByRarity(rarityFilter: string): { string }
	local out = {}
	for _, id in Config.Order do
		if Config.Seeds[id].rarity == rarityFilter then
			table.insert(out, id)
		end
	end
	return out
end
]]
-- Catatan: JANGAN require `SeedRarity` dari dalam `Config.lua` karena `SeedRarity.lua` sudah `require(script.Parent.Config)`
-- (akan menyebabkan circular require). Sebaliknya, module pemanggil (`Shop.lua`, `Garden.lua`, `Shop.client.lua`)
-- yang me-require keduanya (`Config` + `SeedRarity`).

-- ============================================================================
-- 2) src/server/Garden.lua — Roll Tier Kelangkaan Hasil Panen (opsional Fase 1/2)
-- ============================================================================
-- Jika ingin menerapkan `SeedRarity.rollRarity(seedId)` saat panen (selaras GPT-BT):
--[[
local SeedRarity = require(ReplicatedStorage.Shared.SeedRarity)
-- Di `Garden.lua` Harvest handler, sebelum menghitung harga jual / key:
-- local tier = SeedRarity.rollRarity(seedId)
-- Simpan tier ke entry atau gunakan `SeedRarity.RarityMultiplier[tier]` saat Sell.
]]

-- ============================================================================
-- 3) src/client/Shop.client.lua — Tab Filter Rarity (opsional)
-- ============================================================================
-- Existing `Shop.client.lua` sudah mewarnai border kartu dengan `Config.RarityColor[seed.rarity]`
-- dan badge `Strings.t("rarity_" .. seed.rarity)`.
-- Jika ingin tambah tab filter ("Semua" | "Biasa" | "Langka" | "Epik" | "Legenda"):
-- filter visibility `row.Visible = (activeTab == "Semua" or Config.Seeds[seedId].rarity == activeTab)`.

return {}
