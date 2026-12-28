--!strict
-- imports/draft/tests/EventSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local EventSystem = require(script.Parent.Parent.EventSystem)

	describe("getCurrentEvent and isEventActive", function()
		it("prioritizes seasonal events during scheduled dates and falls back to weekly", function()
			local natalTs = 1798243200
			expect(EventSystem.isEventActive("Natal", natalTs)).to.equal(true)
			expect(EventSystem.getCurrentEvent(natalTs).eventName).to.equal("Natal")
			expect(EventSystem.getCurrentEvent(1700000000).kind).to.equal("weekly")
		end)
	end)
end
