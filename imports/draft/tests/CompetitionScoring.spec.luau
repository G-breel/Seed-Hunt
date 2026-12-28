--!strict
-- imports/draft/tests/CompetitionScoring.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local CompetitionScoring = require(script.Parent.Parent.CompetitionScoring)

	describe("calculateScore", function()
		it("computes floor(log10(value) * 1000)", function()
			local score = CompetitionScoring.calculateScore({
				sellPrice = 100,
				rarityMultiplier = 1,
				mutationMultiplier = 1,
			})
			expect(score).to.equal(2000)
		end)

		it("clamps non-positive harvest value to 0", function()
			expect(CompetitionScoring.calculateScore({ sellPrice = 0 })).to.equal(0)
		end)
	end)

	describe("getBracket and getRewards", function()
		it("maps lifetime coins to bracket and adds rank bonus to participation", function()
			expect(CompetitionScoring.getBracket(5000)).to.equal("Emas")
			local rew = CompetitionScoring.getRewards("Emas", 1)
			expect(rew.coins).to.equal(375)
			expect(rew.diamonds).to.equal(22)
		end)
	end)
end
