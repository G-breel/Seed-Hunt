--!strict
-- imports/draft/tests/MutationSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local MutationSystem = require(script.Parent.Parent.MutationSystem)

	describe("rollMutation", function()
		it("caps multi-mutations at 3 stacks", function()
			local muts = MutationSystem.rollMutation("Wortel", 100, Random.new(7))
			expect(#muts <= 3).to.equal(true)
		end)
	end)

	describe("getTotalMultiplier", function()
		it("returns 1.0 when empty and increases with mutations", function()
			expect(MutationSystem.getTotalMultiplier({})).to.equal(1)
			expect(MutationSystem.getTotalMultiplier({ "Emas" }) > 1).to.equal(true)
		end)
	end)

	describe("getVisualHints", function()
		it("returns visual hints matching mutation count", function()
			local hints = MutationSystem.getVisualHints({ "Api", "Es" })
			expect(#hints).to.equal(2)
		end)
	end)
end
