--!strict
-- imports/draft/tests/MutationVisuals.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local MutationVisuals = require(script.Parent.Parent.MutationVisuals)

	describe("applyVisuals and removeVisuals", function()
		it("scales model cleanly and restores on removeVisuals", function()
			local model = Instance.new("Model")
			local part = Instance.new("Part")
			part.Parent = model
			model.PrimaryPart = part

			MutationVisuals.applyVisuals(model, { "Gigantisme", "Api" })
			expect(model:GetScale() > 1.4).to.equal(true)
			MutationVisuals.removeVisuals(model)
			expect(model:GetScale()).to.equal(1)
			model:Destroy()
		end)
	end)
end
