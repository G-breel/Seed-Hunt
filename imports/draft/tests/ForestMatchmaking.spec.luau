--!strict
-- imports/draft/tests/ForestMatchmaking.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local ForestMatchmaking = require(script.Parent.Parent.ForestMatchmaking)

	describe("findMatch", function()
		it("groups queued players within level +-2 bracket", function()
			ForestMatchmaking.joinQueue(11, 4, 1000)
			ForestMatchmaking.joinQueue(12, 6, 1001)
			ForestMatchmaking.joinQueue(13, 15, 1002)
			local matches = ForestMatchmaking.findMatch(2)
			expect(#matches).to.equal(1)
			expect(#matches[1].players).to.equal(2)
			ForestMatchmaking.leaveQueue(13)
		end)
	end)
end
