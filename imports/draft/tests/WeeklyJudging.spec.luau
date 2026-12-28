--!strict
-- imports/draft/tests/WeeklyJudging.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local WeeklyJudging = require(script.Parent.Parent.WeeklyJudging)

	describe("lock, judge, and idempotent distribution", function()
		it("judges highest harvest score #1 and prevents duplicate payouts", function()
			WeeklyJudging.resetPlots()
			WeeklyJudging.submitPlot({ userId = 1, totalCoinsEarned = 6000, harvestScore = 4100 })
			WeeklyJudging.submitPlot({ userId = 2, totalCoinsEarned = 8000, harvestScore = 4500 })
			local wId = WeeklyJudging.lockCompetition("W_UNIT")
			expect(WeeklyJudging.submitPlot({ userId = 3, totalCoinsEarned = 0, harvestScore = 100 })).to.equal(false)
			local winners = WeeklyJudging.judgeAll()
			expect(winners[1].userId).to.equal(2)
			expect(WeeklyJudging.distributeRewards(winners, wId)).to.equal(2)
			expect(WeeklyJudging.distributeRewards(winners, wId)).to.equal(0)
			WeeklyJudging.resetPlots()
		end)
	end)
end
