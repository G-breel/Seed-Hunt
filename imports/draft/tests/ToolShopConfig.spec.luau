--!strict
-- imports/draft/tests/ToolShopConfig.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local ToolShopConfig = require(script.Parent.Parent.ToolShopConfig)

	describe("getHighestGrowthMultiplier", function()
		it("applies only the highest active growth boost without stacking", function()
			expect(ToolShopConfig.getHighestGrowthMultiplier(1.5, true, 1.25)).to.equal(2.0)
			expect(ToolShopConfig.getHighestGrowthMultiplier(1.2, false, nil)).to.equal(1.2)
		end)
	end)
end
