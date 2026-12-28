--!strict
-- imports/draft/tests/SafetyNet.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local SafetyNet = require(script.Parent.Parent.SafetyNet)

	describe("grantFreeSeed", function()
		it("grants Wortel when broke and enforces 10m cooldown", function()
			SafetyNet.clearSession(nil)
			local profile: any = { coins = 5, seeds = {}, harvest = {}, plantedCount = 0 }
			local ok1, seedId = SafetyNet.grantFreeSeed(nil, profile, 1000)
			expect(ok1).to.equal(true)
			expect(seedId).to.equal("Wortel")
			profile.seeds.Wortel = 0
			local ok2 = SafetyNet.grantFreeSeed(nil, profile, 1100)
			expect(ok2).to.equal(false)
			SafetyNet.clearSession(nil)
		end)
	end)
end
