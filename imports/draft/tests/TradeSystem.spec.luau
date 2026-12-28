--!strict
-- imports/draft/tests/TradeSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local TradeSystem = require(script.Parent.Parent.TradeSystem)

	describe("trade lifecycle", function()
		it("swaps items after both confirm and applies 3s cooldown", function()
			local pA = { harvest = { Wortel = 4 } }
			local pB = { harvest = { Tomat = 2 } }
			local tr = TradeSystem.createTrade(201, 202, pA, pB, 5000)
			expect(tr).to.be.ok()
			local t = tr :: any
			expect(TradeSystem.addItem(t.id, 201, "Wortel", 2, 5001)).to.equal(true)
			expect(TradeSystem.addItem(t.id, 202, "Tomat", 1, 5001)).to.equal(true)
			TradeSystem.confirm(t.id, 201, 5002)
			TradeSystem.confirm(t.id, 202, 5002)
			expect(TradeSystem.execute(t.id, 5003)).to.equal(true)
			expect(pA.harvest.Tomat).to.equal(1)
			local blocked, err = TradeSystem.createTrade(201, 203, pA, pB, 5004)
			expect(blocked).to.equal(nil)
			expect(err).to.equal("trade_cooldown")
		end)
	end)
end
