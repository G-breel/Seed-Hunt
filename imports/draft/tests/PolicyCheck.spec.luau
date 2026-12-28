--!strict
-- imports/draft/tests/PolicyCheck.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local PolicyCheck = require(script.Parent.Parent.PolicyCheck)

	describe("getOddsDisplay", function()
		it("formats percentage odds cleanly", function()
			local text = PolicyCheck.getOddsDisplay({
				{ name = "Biasa", chancePercent = 70 },
				{ name = "Legenda", chancePercent = 3 },
			})
			expect(string.find(text, "Legenda: 3.0%%", 1, true) ~= nil).to.equal(true)
			expect(PolicyCheck.getOddsDisplay({})).to.equal("")
		end)
	end)
end
