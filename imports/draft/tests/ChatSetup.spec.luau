--!strict
-- imports/draft/tests/ChatSetup.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local ChatSetup = require(script.Parent.Parent.ChatSetup)

	describe("filterMessage and setupChat", function()
		it("handles empty strings safely and registers commands", function()
			expect(ChatSetup.filterMessage("", 1)).to.equal("")
			ChatSetup.setCommandHandler("trade", function(_player, _args) end)
			ChatSetup.registerCommands()
		end)
	end)
end
