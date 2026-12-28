--!strict
-- imports/draft/tests/PvPSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local PvPSystem = require(script.Parent.Parent.PvPSystem)

	describe("canAttackPlayer and pvpDeath", function()
		it("enforces safe zone, +-1 bracket, and 10% coin drop", function()
			local a = { userId = 1, level = 5, position = Vector3.new(100, 0, 0), coins = 100, protectedUntil = 0 }
			local b = { userId = 2, level = 6, position = Vector3.new(104, 0, 0), coins = 300, protectedUntil = 0 }
			expect(PvPSystem.canAttackPlayer(a, b, 1000)).to.equal(true)
			local drop = PvPSystem.pvpDeath(b, a, 1000)
			expect(drop).to.equal(30)
			expect(PvPSystem.canAttackPlayer(a, b, 1010)).to.equal(false)
		end)
	end)
end
