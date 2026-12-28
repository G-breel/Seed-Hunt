--!strict
-- imports/draft/tests/AchievementsConfig.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local AchievementsConfig = require(script.Parent.Parent.AchievementsConfig)

	describe("claimAchievement", function()
		it("grants coins and diamonds when stat target is reached", function()
			local profile: any = { coins = 0, diamonds = 0, stats = { planted = 1 } }
			local ok, rew = AchievementsConfig.claimAchievement(profile, "ach_plant_first")
			expect(ok).to.equal(true)
			expect(rew.diamonds).to.equal(2)
			local dup, _, err = AchievementsConfig.claimAchievement(profile, "ach_plant_first")
			expect(dup).to.equal(false)
			expect(err).to.equal("already_claimed")
		end)
	end)
end
