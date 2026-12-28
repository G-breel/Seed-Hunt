--!strict
-- imports/draft/tests/SeedRarity.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local SeedRarity = require(script.Parent.Parent.SeedRarity)

	describe("getSeed", function()
		it("resolves Cabai and legacy alias Naga", function()
			local cabai = SeedRarity.getSeed("Cabai")
			local naga = SeedRarity.getSeed("Naga")
			expect(cabai).to.be.ok()
			expect(naga).to.equal(cabai)
		end)

		it("returns nil for unknown seed", function()
			expect(SeedRarity.getSeed("BukanBibit")).to.equal(nil)
		end)
	end)

	describe("rollRarity", function()
		it("returns a valid tier deterministically", function()
			local tier = SeedRarity.rollRarity("Wortel", Random.new(123))
			expect(SeedRarity.RarityMultiplier[tier]).to.be.ok()
		end)

		it("falls back to Biasa for unknown seeds", function()
			expect(SeedRarity.rollRarity("Unknown")).to.equal("Biasa")
		end)
	end)
end
