--!strict
-- imports/draft/tests/LocalizationEntries.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local LocalizationEntries = require(script.Parent.Parent.LocalizationEntries)

	describe("getEntriesForRoblox", function()
		it("returns non-empty unique entries", function()
			local entries = LocalizationEntries.getEntriesForRoblox()
			expect(#entries >= 100).to.equal(true)
			local seen: { [string]: boolean } = {}
			for _, row in entries do
				expect(seen[row.Key]).to.equal(nil)
				seen[row.Key] = true
			end
		end)
	end)

	describe("applyToTable", function()
		it("invokes SetEntries on a mock LocalizationTable", function()
			local captured: any = nil
			local mockTable = {
				SetEntries = function(_self: any, data: any)
					captured = data
				end,
			}
			LocalizationEntries.applyToTable(mockTable :: any)
			expect(captured).to.be.ok()
			expect(#captured > 0).to.equal(true)
		end)
	end)
end
