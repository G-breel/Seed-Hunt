--!strict
-- imports/draft/tests/HighlightManager.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local HighlightManager = require(script.Parent.Parent.HighlightManager)

	describe("highlight limit and clearing", function()
		it("caps highlight pool at 31 and clears cleanly", function()
			expect(HighlightManager.MAX_HIGHLIGHTS).to.equal(31)
			local part = Instance.new("Part")
			HighlightManager.setHover(part)
			HighlightManager.setSelected(part, true)
			HighlightManager.clearAll()
			part:Destroy()
		end)
	end)
end
