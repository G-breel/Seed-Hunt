--!strict
-- imports/draft/tests/AnalyticsLogger.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local AnalyticsLogger = require(script.Parent.Parent.AnalyticsLogger)

	describe("logError and logEconomy", function()
		it("deduplicates identical errors within 15s and rejects invalid amounts", function()
			expect(AnalyticsLogger.logError("SpecScript", "ErrMsg", "line 1", 3000)).to.equal(true)
			expect(AnalyticsLogger.logError("SpecScript", "ErrMsg", "line 1", 3005)).to.equal(false)
			expect(AnalyticsLogger.logEconomy(nil, "Source", "Coins", 0, 0, "Test")).to.equal(false)
		end)
	end)
end
