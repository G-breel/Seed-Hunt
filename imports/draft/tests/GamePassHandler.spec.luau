--!strict
-- imports/draft/tests/GamePassHandler.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local GamePassHandler = require(script.Parent.Parent.GamePassHandler)

	describe("pass benefits and overrides", function()
		it("applies overrides and keeps competition plots unboosted", function()
			local mockPlayer: any = { UserId = 404 }
			GamePassHandler.grantPassOverride(mockPlayer, "Speed2x", true)
			expect(GamePassHandler.getPassBenefits(mockPlayer).growthSpeedMultiplier).to.equal(2.0)
			expect(GamePassHandler.getCompetitionBenefits().growthSpeedMultiplier).to.equal(1.0)
			GamePassHandler.clearCache(mockPlayer)
		end)
	end)
end
