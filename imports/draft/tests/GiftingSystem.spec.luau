--!strict
-- imports/draft/tests/GiftingSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local GiftingSystem = require(script.Parent.Parent.GiftingSystem)

	describe("sendGift and claimGifts", function()
		it("queues gifts and transfers items on claim", function()
			local okSelf, _, err = GiftingSystem.sendGift(1, "A", 1, "PotionLuck", 1, 100)
			expect(okSelf).to.equal(false)
			expect(err).to.equal("cannot_gift_self")

			local ok = GiftingSystem.sendGift(1, "Budi", 88, "PotionLuck", 2, 101)
			expect(ok).to.equal(true)
			local profile: any = {}
			local claimed = GiftingSystem.claimGifts(88, profile)
			expect(#claimed).to.equal(1)
			expect(profile.items.PotionLuck).to.equal(2)
		end)
	end)
end
