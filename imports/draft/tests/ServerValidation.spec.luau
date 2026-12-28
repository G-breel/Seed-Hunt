--!strict
-- imports/draft/tests/ServerValidation.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local ServerValidation = require(script.Parent.Parent.ServerValidation)

	describe("validateMovement, validateAttack, flagViolation", function()
		it("detects speed/reach cheats and triggers kick on 3rd violation", function()
			ServerValidation.clearPlayer(88)
			expect(ServerValidation.validateMovement(88, Vector3.zero, 1, 100)).to.equal(true)
			local okFast, errFast = ServerValidation.validateMovement(88, Vector3.new(300, 0, 0), 1, 101)
			expect(okFast).to.equal(false)
			expect(errFast).to.equal("speed_exceeded")
			expect(ServerValidation.flagViolation(nil, 88, "speed", 102).shouldKick).to.equal(false)
			expect(ServerValidation.flagViolation(nil, 88, "speed", 103).shouldKick).to.equal(false)
			expect(ServerValidation.flagViolation(nil, 88, "speed", 104).shouldKick).to.equal(true)
			ServerValidation.clearPlayer(88)
		end)
	end)
end
