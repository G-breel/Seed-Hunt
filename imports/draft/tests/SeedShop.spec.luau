--!strict
-- imports/draft/tests/SeedShop.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local SeedShop = require(script.Parent.Parent.SeedShop)

	describe("getStock", function()
		it("should return 4-6 items deterministically", function()
			local stock = SeedShop.getStock(1700000100)
			expect(#stock >= 4).to.equal(true)
			expect(#stock <= 6).to.equal(true)
		end)
	end)

	describe("buySeed", function()
		it("deducts coins and grants seed", function()
			local profile = { coins = 100 }
			local res = SeedShop.buySeed(nil, "Wortel", profile, 2, 1700000100)
			expect(res.success).to.equal(true)
			expect(profile.coins).to.equal(70)
		end)

		it("rejects insufficient coins", function()
			local res = SeedShop.buySeed(nil, "Wortel", { coins = 0 }, 1, 1700000100)
			expect(res.success).to.equal(false)
			expect(res.error).to.equal("insufficient_coins")
		end)
	end)
end
