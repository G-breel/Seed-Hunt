--!strict
-- imports/draft/tests/LeaderboardStore.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local LeaderboardStore = require(script.Parent.Parent.LeaderboardStore)

	describe("categories and invalid guards", function()
		it("exposes 3 categories and rejects invalid category writes", function()
			expect(#LeaderboardStore.Categories).to.equal(3)
			local mockPlayer: any = { UserId = 9001 }
			local ok = LeaderboardStore.updateScore(mockPlayer, "InvalidCat" :: any, 100, true)
			expect(ok).to.equal(false)
			expect(#LeaderboardStore.getTop("InvalidCat" :: any, 10)).to.equal(0)
		end)
	end)
end
