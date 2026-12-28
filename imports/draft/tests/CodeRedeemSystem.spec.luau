--!strict
-- imports/draft/tests/CodeRedeemSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local CodeRedeemSystem = require(script.Parent.Parent.CodeRedeemSystem)

	describe("redeemCode", function()
		it("redeems case-insensitive valid promo codes once", function()
			local profile: any = { coins = 0, diamonds = 0 }
			local res = CodeRedeemSystem.redeemCode(nil, " seedhunt1 ", profile, 1700000000)
			expect(res.success).to.equal(true)
			expect(profile.coins).to.equal(75)
			local dup = CodeRedeemSystem.redeemCode(nil, "SEEDHUNT1", profile, 1700000005)
			expect(dup.success).to.equal(false)
			expect(dup.error).to.equal("already_redeemed")
		end)

		it("rejects unknown codes", function()
			local res = CodeRedeemSystem.redeemCode(nil, "NOPE", { coins = 0 }, 1700000000)
			expect(res.success).to.equal(false)
			expect(res.error).to.equal("code_not_found")
		end)
	end)
end
