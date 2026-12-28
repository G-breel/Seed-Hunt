--!strict
-- imports/draft/tests/ToolShop.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local ToolShop = require(script.Parent.Parent.ToolShop)

	describe("getTools and buyTool", function()
		it("lists 8 tools and blocks duplicate permanent purchase", function()
			expect(#ToolShop.getTools()).to.equal(8)
			local profile: any = { coins = 200 }
			local r1 = ToolShop.buyTool(nil, "Cangkul", profile)
			local r2 = ToolShop.buyTool(nil, "Cangkul", profile)
			expect(r1.success).to.equal(true)
			expect(r2.success).to.equal(false)
			expect(r2.error).to.equal("already_owned")
		end)
	end)
end
