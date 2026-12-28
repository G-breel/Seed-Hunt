--!strict
-- imports/draft/tests/LoginStreak.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local LoginStreak = require(script.Parent.Parent.LoginStreak)

	describe("claimReward", function()
		it("grants sequential rewards and blocks same-day double claims", function()
			local ts1 = os.time({ year = 2026, month = 12, day = 1, hour = 10 })
			local profile = { loginStreak = 0, lastLogin = "", coins = 0, diamonds = 0 }
			local ok1 = LoginStreak.claimReward(profile, ts1)
			local okDup, _, err = LoginStreak.claimReward(profile, ts1 + 60)
			expect(ok1).to.equal(true)
			expect(profile.coins).to.equal(25)
			expect(okDup).to.equal(false)
			expect(err).to.equal("already_claimed")
		end)

		it("resets streak after missing a UTC day", function()
			local ts1 = os.time({ year = 2026, month = 12, day = 1, hour = 10 })
			local profile = { loginStreak = 4, lastLogin = "2026-12-01", coins = 0, diamonds = 0 }
			local status = LoginStreak.checkStreak(profile, ts1 + 86400 * 3)
			expect(status.isReset).to.equal(true)
			expect(status.day).to.equal(1)
		end)
	end)
end
