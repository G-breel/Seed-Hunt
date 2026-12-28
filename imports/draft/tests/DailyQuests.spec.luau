--!strict
-- imports/draft/tests/DailyQuests.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local DailyQuests = require(script.Parent.Parent.DailyQuests)

	describe("getDailyQuests", function()
		it("picks 3 deterministic quests for a UTC date", function()
			local a = DailyQuests.getDailyQuests("2026-12-27")
			local b = DailyQuests.getDailyQuests("2026-12-27")
			expect(#a).to.equal(3)
			expect(a[1].id).to.equal(b[1].id)
		end)
	end)

	describe("claimQuest", function()
		it("grants 12 gems and all-clear chest on completing all 3", function()
			local profile: any = { coins = 0, diamonds = 0 }
			local quests = DailyQuests.getDailyQuests("2026-12-27")
			for _, q in quests do
				DailyQuests.recordProgress(profile, q.goalType, q.target, "2026-12-27")
			end
			for _, q in quests do
				local ok = DailyQuests.claimQuest(q.id, profile, "2026-12-27")
				expect(ok).to.equal(true)
			end
			expect(profile.diamonds).to.equal(12)
			expect(profile.items.PetiPanenKecil).to.equal(1)
		end)
	end)
end
