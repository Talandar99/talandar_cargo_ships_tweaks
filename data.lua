local ship = data.raw["locomotive"]["cargo_ship_engine"]
ship.energy_source = ship.energy_source or {}
--ship.energy_source.effectivity = 1
ship.energy_source.effectivity = 2
ship.energy_source.fuel_inventory_size = 10

-- oil rig
if data.raw["electric-pole"]["or_pole"] then
	data.raw["electric-pole"]["or_pole"].supply_area_distance = 7.5 --old was 4.5
end

--if data.raw["storage-tank"]["or_tank"] then
--data.raw["storage-tank"]["or_tank"].fluid_box.volume = 150000 --overrides default settings
--data.raw["storage-tank"]["or_tank"].fluid_box.volume = 300000 --overrides default settings
--end
if data.raw["generator"]["or_power_electric"] then
	local gen = data.raw["generator"]["or_power_electric"]
	gen.fluid_box.filter = nil
	gen.max_power_output = "350kW" --was 850
	gen.energy_source.output_flow_limit = "350kW" --was 850
	gen.fluid_box.volume = 500
	gen.effectivity = 5000
end

if data.raw["cargo-wagon"]["cargo_ship"] then
	data.raw["cargo-wagon"]["cargo_ship"].inventory_size = 500
end

if data.raw["car"]["indep-boat"] then
	data.raw["car"]["indep-boat"].inventory_size = 40
	data.raw["car"]["indep-boat"].energy_source.effectivity = 2
end

if data.raw["cargo-wagon"]["boat"] then
	data.raw["cargo-wagon"]["boat"].inventory_size = 40
	data.raw["cargo-wagon"]["boat"].weight = 4000
end

if data.raw["locomotive"]["boat_engine"] then
	data.raw["locomotive"]["boat_engine"].energy_source.effectivity = 2
end

-------------------------------------------------------------------------------
-- oil rig
-------------------------------------------------------------------------------
if mods["cargo-ships-oil-rig"] then
	data.raw["item"]["oil_rig"].weight = 1000 * kg
	if data.raw["mining-drill"]["oil_rig"] then
		data.raw["mining-drill"]["oil_rig"].energy_usage = "120kW" -- was 750
	end
	local t = data.raw["technology"]["deep_sea_oil_extraction"]
	t.prerequisites = {
		"oil-gathering",
		"concrete",
	}

	t.unit = {
		count = 300,
		ingredients = {
			{ "automation-science-pack", 1 },
			{ "logistic-science-pack", 1 },
		},
		time = 30,
	}
	if data.raw["recipe"]["oil_rig"] then
		data.raw["recipe"]["oil_rig"].ingredients = {
			{ type = "item", name = "steel-plate", amount = 200 },
			{ type = "item", name = "iron-gear-wheel", amount = 50 },
			{ type = "item", name = "pipe", amount = 100 },
			{ type = "item", name = "steam-engine", amount = 3 },
			{ type = "item", name = "storage-tank", amount = 6 },
			{ type = "item", name = "concrete", amount = 100 },
		}
	end
end
-------------------------------------------------------------------------------
-- port
-------------------------------------------------------------------------------
if data.raw["recipe"]["port"] then
	data.raw["recipe"]["port"].ingredients = {
		{ type = "item", name = "steel-plate", amount = 5 },
		{ type = "item", name = "iron-plate", amount = 20 },
	}
end
-------------------------------------------------------------------------------
