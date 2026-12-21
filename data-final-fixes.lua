if mods["space-exploration"] then
	if not data.raw["fish"]["fish"].collision_mask.colliding_with_tiles_only then
		data.raw["fish"]["fish"].collision_mask.colliding_with_tiles_only = true
	end
end

data:extend({
	{
		type = "fuel-category",
		name = "cargo-ship-fuel",
	},
})

local max_fuel_per_stack = util.parse_energy("1000MJ")

for _, prototypes in pairs(data.raw) do
	if type(prototypes) == "table" then
		for _, prototype in pairs(prototypes) do
			if
				type(prototype) == "table"
				and type(prototype.fuel_value) == "string"
				and prototype.fuel_categories
				and prototype.stack_size
			then
				local is_chemical = false
				for _, category in pairs(prototype.fuel_categories) do
					if category == "chemical" then
						is_chemical = true
						break
					end
				end

				if
					is_chemical
					and util.parse_energy(prototype.fuel_value) * prototype.stack_size <= max_fuel_per_stack
				then
					local has_category = false
					for _, category in pairs(prototype.fuel_categories) do
						if category == "cargo-ship-fuel" then
							has_category = true
							break
						end
					end
					if not has_category then
						table.insert(prototype.fuel_categories, "cargo-ship-fuel")
					end
				end
			end
		end
	end
end

for _, entity in pairs({
	data.raw["locomotive"]["cargo_ship_engine"],
	data.raw["locomotive"]["boat_engine"],
	data.raw["car"]["indep-boat"],
}) do
	if entity then
		entity.energy_source.fuel_categories = { "cargo-ship-fuel" }
	end
end

-- weight
if data.raw["cargo-wagon"]["cargo_ship"] then
	data.raw["cargo-wagon"]["cargo_ship"].weight = 50000
end

if mods["cargo-ships"] then
	if data.raw["recipe"]["floating-electric-pole"] then
		data.raw["recipe"]["floating-electric-pole"].ingredients = {
			{ type = "item", name = "iron-plate", amount = 5 },
			{ type = "item", name = "big-electric-pole", amount = 2 },
			{ type = "item", name = "barrel", amount = 4 },
		}
	end

	if data.raw["recipe"]["boat"] then
		data.raw["recipe"]["boat"].ingredients = {
			{ type = "item", name = "steel-plate", amount = 40 },
			{ type = "item", name = "engine-unit", amount = 15 },
			{ type = "item", name = "iron-gear-wheel", amount = 15 },
			{ type = "item", name = "iron-plate", amount = 20 },
		}
	end

	if data.raw["recipe"]["cargo_ship"] then
		data.raw["recipe"]["cargo_ship"].ingredients = {
			{ type = "item", name = "steel-plate", amount = 220 },
			{ type = "item", name = "engine-unit", amount = 50 },
			{ type = "item", name = "iron-gear-wheel", amount = 60 },
			{ type = "item", name = "iron-plate", amount = 60 },
		}
	end

	if data.raw["recipe"]["oil_tanker"] then
		data.raw["recipe"]["oil_tanker"].ingredients = {
			{ type = "item", name = "steel-plate", amount = 180 },
			{ type = "item", name = "engine-unit", amount = 50 },
			{ type = "item", name = "iron-gear-wheel", amount = 60 },
			{ type = "item", name = "iron-plate", amount = 60 },
			{ type = "item", name = "storage-tank", amount = 6 },
		}
	end

	if data.raw["recipe"]["buoy"] then
		data.raw["recipe"]["buoy"].ingredients = {
			{ type = "item", name = "iron-plate", amount = 5 },
			{ type = "item", name = "barrel", amount = 2 },
			{ type = "item", name = "electronic-circuit", amount = 2 },
		}
	end

	if data.raw["recipe"]["chain_buoy"] then
		data.raw["recipe"]["chain_buoy"].ingredients = {
			{ type = "item", name = "iron-plate", amount = 5 },
			{ type = "item", name = "barrel", amount = 2 },
			{ type = "item", name = "electronic-circuit", amount = 2 },
		}
	end
end

-- hide bridge and all related things
if settings.startup["tldr-disable-old-train-bridge"].value then
	-- items
	if data.raw["item"]["bridge_base"] then
		data.raw["item"]["bridge_base"].hidden = true
		data.raw["item"]["bridge_base"].hidden_in_factoriopedia = true
	end

	if data.raw["item"]["bridge_gate"] then
		data.raw["item"]["bridge_gate"].hidden = true
		data.raw["item"]["bridge_gate"].hidden_in_factoriopedia = true
	end

	-- hide train-stop entity
	if data.raw["train-stop"]["bridge_base"] then
		local e = data.raw["train-stop"]["bridge_base"]
		e.selectable_in_game = false
		e.flags = {
			"placeable-neutral",
			"not-blueprintable",
			"not-deconstructable",
			"not-upgradable",
		}
		e.hidden_in_factoriopedia = true
	end

	-- hide gate entity
	if data.raw["gate"]["bridge_gate"] then
		local g = data.raw["gate"]["bridge_gate"]
		g.selectable_in_game = false
		g.flags = {
			"placeable-neutral",
			"not-blueprintable",
			"not-deconstructable",
		}
		g.hidden_in_factoriopedia = true
	end

	-- hide recipes
	if data.raw["recipe"]["bridge_base"] then
		data.raw["recipe"]["bridge_base"].enabled = false
		data.raw["recipe"]["bridge_base"].hidden = true
		data.raw["recipe"]["bridge_base"].hidden_in_factoriopedia = true
	end

	if data.raw["recipe"]["bridge_gate"] then
		data.raw["recipe"]["bridge_gate"].enabled = false
		data.raw["recipe"]["bridge_gate"].hidden = true
		data.raw["recipe"]["bridge_gate"].hidden_in_factoriopedia = true
	end

	local function hide_technology_and_rewire(old_tech, new_tech)
		local old = data.raw.technology[old_tech]
		local new = data.raw.technology[new_tech]

		if not old or not new then
			return
		end

		for _, tech in pairs(data.raw.technology) do
			if tech.prerequisites then
				for i = #tech.prerequisites, 1, -1 do
					if tech.prerequisites[i] == old_tech then
						table.remove(tech.prerequisites, i)

						local exists = false
						for _, p in pairs(tech.prerequisites) do
							if p == new_tech then
								exists = true
								break
							end
						end

						if not exists then
							table.insert(tech.prerequisites, new_tech)
						end
					end
				end
			end
		end

		if old.effects then
			new.effects = new.effects or {}
			for _, effect in pairs(old.effects) do
				table.insert(new.effects, effect)
			end
		end

		old.hidden = true
		old.enabled = false
	end
	data.raw["technology"]["automated_bridges"].effects = {}
	hide_technology_and_rewire("automated_bridges", "automated_water_transport")
end
