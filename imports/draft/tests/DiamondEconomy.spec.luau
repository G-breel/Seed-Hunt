--!strict
-- imports/draft/tests/DiamondEconomy.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local DiamondEconomy = require(script.Parent.Parent.DiamondEconomy)

	describe("grantDiamonds and spendDiamonds", function()
		it("updates balance and prevents negative spend", function()
			local profile = { diamonds = 10 }
			local okGrant, bal = DiamondEconomy.grantDiamonds(nil, profile, 15, "quest")
			expect(okGrant).to.equal(true)
			expect(bal).to.equal(25)
			local okSpend = DiamondEconomy.spendDiamonds(nil, profile, 15, "skip_restock")
			expect(okSpend).to.equal(true)
			local okFail, err = DiamondEconomy.spendDiamonds(nil, profile, 99, "legend_pack")
			expect(okFail).to.equal(false)
			expect(err).to.equal("insufficient_diamonds")
		end)
	end)
end
