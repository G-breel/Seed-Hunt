--!strict
-- imports/draft/tests/ReceiptHandler.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local ReceiptHandler = require(script.Parent.Parent.ReceiptHandler)

	describe("handleReceipt", function()
		it("grants diamonds idempotently for duplicate PurchaseId", function()
			local mockProfile: any = { diamonds = 0 }
			ReceiptHandler.setProfileResolver(function(uid: number)
				return if uid == 555 then mockProfile else nil
			end)
			local info = {
				PlayerId = 555,
				PlaceIdWherePurchased = 1,
				PurchaseId = "test_rcpt_555",
				ProductId = 100001,
				CurrencySpent = 50,
			}
			local d1 = ReceiptHandler.handleReceipt(info)
			local d2 = ReceiptHandler.handleReceipt(info)
			expect(d1).to.equal(Enum.ProductPurchaseDecision.PurchaseGranted)
			expect(d2).to.equal(Enum.ProductPurchaseDecision.PurchaseGranted)
			expect(mockProfile.diamonds).to.equal(100)
		end)
	end)
end
