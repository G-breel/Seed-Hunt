--!strict
-- imports/draft/tests/ReportBlock.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local ReportBlock = require(script.Parent.Parent.ReportBlock)

	describe("reportPlayer and blockPlayer", function()
		it("enforces report cooldown and toggles block state", function()
			local ok1 = ReportBlock.reportPlayer(30, 40, "scam", "detail", 2000)
			local ok2, err = ReportBlock.reportPlayer(30, 40, "scam", "spam", 2005)
			expect(ok1).to.equal(true)
			expect(ok2).to.equal(false)
			expect(err).to.equal("report_cooldown")

			local profile: any = {}
			expect(ReportBlock.blockPlayer(30, 40, profile)).to.equal(true)
			expect(ReportBlock.isBlocked(30, 40)).to.equal(true)
			ReportBlock.unblockPlayer(30, 40, profile)
			expect(ReportBlock.isBlocked(30, 40)).to.equal(false)
		end)
	end)
end
