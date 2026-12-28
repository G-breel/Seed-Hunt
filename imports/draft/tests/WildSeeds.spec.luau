--!strict
-- imports/draft/tests/WildSeeds.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local WildSeeds = require(script.Parent.Parent.WildSeeds)

	describe("spawnWildSeed and harvestWild", function()
		it("allows only first player to claim an active spot before respawn", function()
			WildSeeds.spawnWildSeed("PinggirHutan", "spec_spot_1", 1000)
			local prof: any = {}
			local ok1, seed = WildSeeds.harvestWild(nil, "spec_spot_1", prof, 1005)
			local ok2, _, err = WildSeeds.harvestWild(nil, "spec_spot_1", prof, 1006)
			expect(ok1).to.equal(true)
			expect(seed).to.be.ok()
			expect(ok2).to.equal(false)
			expect(err).to.equal("already_harvested")
		end)
	end)
end
