--!strict
-- imports/draft/tests/CombatSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local CombatSystem = require(script.Parent.Parent.CombatSystem)

	describe("boss phases and weapon attack", function()
		it("transitions BosBeruang through 3 phases and yields loot on defeat", function()
			local boss = CombatSystem.createEnemy("spec_boss", "BosBeruang")
			CombatSystem.takeDamage(boss, 250)
			expect(boss.phase).to.equal(2)
			local died, loot = CombatSystem.takeDamage(boss, 400)
			expect(died).to.equal(true)
			expect(loot).to.be.ok()
			expect((loot :: any).rareItem).to.equal("TrofiBeruang")
		end)
	end)
end
