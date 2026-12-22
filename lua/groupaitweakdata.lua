local function multiply_value(val, mul)
	if type(val) == "number" then
		return val * mul
	elseif type(val) == "table" then
		return table.collect(val, function(v) return multiply_value(v, mul) end)
	else
		return val
	end
end

Hooks:PostHook(GroupAITweakData, "init", "init_sss", function(self)
	self.smoke_and_flash_grenade_timeout = multiply_value(self.smoke_and_flash_grenade_timeout, 0.75)
	self.min_grenade_timeout = multiply_value(self.min_grenade_timeout, 0.75)
	self.no_grenade_push_delay = multiply_value(self.no_grenade_push_delay, 1.25)

	self.besiege.assault.force = multiply_value(self.besiege.assault.force, 0.35)

	local one_down = Global.game_settings and Global.game_settings.one_down
	for special, limit in pairs(self.special_unit_spawn_limits) do
		self.special_unit_spawn_limits[special] = (one_down or special == "shield") and math.min(special == "tank" and 1 or 2, limit) or 0
	end

	for _, tactics in pairs(self._tactics) do
		table.delete(tactics, "charge")
		if not table.contains(tactics, "ranged_fire") then
			table.insert(tactics, "ranged_fire")
		end
	end

	local special_weights = {
		tank = { prio = 1, mul = 0.35 },
		shield = { prio = 2, mul = 0.65 },
		default = { prio = 3, mul = 0.5 }
	}
	local remove_units = {
		marshal_marksman = true,
		marshal_shield = true
	}
	local shield_providers = {
		tank = true,
		shield = true
	}
	local shield_deniers = {
		spooc = true,
		taser = true
	}
	local removed_groups = {}
	for _, group_ai_state_name in pairs({ "besiege", "street", "safehouse" }) do
		for _, assault_state in pairs(self[group_ai_state_name]) do
			if type(assault_state) == "table" and type(assault_state.groups) == "table" then
				for group_name, weights in pairs(assault_state.groups) do
					local group = self.enemy_spawn_groups[group_name]
					if group then
						local special_group_weight
						for i, data in table.reverse_ipairs(group.spawn) do
							if remove_units[data.unit] then
								table.remove(group.spawn, i)
							else
								local special_type = self.unit_categories[data.unit].special_type
								if special_type then
									data.amount_max = 1
									data.amount_min = math.min(data.amount_max, data.amount_min or 0)
									data.freq = multiply_value(data.freq, 0.75)
									if data.amount_min > 0 then
										local special_weight = special_weights[special_type] or special_weights.default
										if not special_group_weight or special_weight.prio < special_group_weight.prio then
											special_group_weight = special_weight
										end
									end
								end
								if shield_providers[special_type] and not table.contains(data.tactics, "shield") then
									data.tactics = clone(data.tactics)
									table.insert(data.tactics, "shield")
								elseif not shield_deniers[special_type] and not table.contains(data.tactics, "shield_cover") then
									data.tactics = clone(data.tactics)
									table.insert(data.tactics, "shield_cover")
								end
							end
						end
						if #group.spawn == 0 then
							self.enemy_spawn_groups[group_name] = nil
							assault_state.groups[group_name] = nil
							removed_groups[group_name] = true
						elseif special_group_weight then
							assault_state.groups[group_name] = multiply_value(weights, special_group_weight.mul)
						end
					elseif removed_groups[group_name] then
						assault_state.groups[group_name] = nil
					end
				end
			end
		end
	end
end)
