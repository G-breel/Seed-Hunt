--!strict
-- imports/draft/tests/WeatherSystem.spec.luau
declare function describe(name: string, cb: () -> ()): ()
declare function it(name: string, cb: () -> ()): ()
declare function expect(val: any): any

return function()
	local WeatherSystem = require(script.Parent.Parent.WeatherSystem)

	describe("getCurrentWeather and getNextWeather", function()
		it("returns valid weather state with positive remaining time", function()
			local cur = WeatherSystem.getCurrentWeather(1700000100)
			local nxt = WeatherSystem.getNextWeather(1700000100)
			expect(cur.id).to.be.ok()
			expect(nxt.id).to.be.ok()
			expect(WeatherSystem.getTimeRemaining(1700000100) > 0).to.equal(true)
		end)
	end)

	describe("pickMeteorBonusPlot", function()
		it("returns nil for empty plots and a valid plot id otherwise", function()
			expect(WeatherSystem.pickMeteorBonusPlot({}, 100)).to.equal(nil)
			local chosen = WeatherSystem.pickMeteorBonusPlot({ "p1", "p2" }, 100)
			expect(chosen == "p1" or chosen == "p2").to.equal(true)
		end)
	end)
end
