local function register_special_types(gstate)
	gstate._special_unit_types.sniper = true
end

Hooks:PostHook(GroupAIStateBase, "_init_misc_data", "_init_misc_data_sss", register_special_types)
Hooks:PostHook(GroupAIStateBase, "on_simulation_started", "on_simulation_started_sss", register_special_types)

function GroupAIStateBase:_process_recurring_grp_SO() end

Hooks:PostHook(GroupAIStateBase, "_remove_group_member", "_remove_group_member_sss", function(self, group, u_key, is_casualty)
	self._provides_shield_groups = self._provides_shield_groups or {}
	self._needs_shield_groups = self._needs_shield_groups or {}

	if not self._groups[group.id] then
		self._provides_shield_groups[group.id] = nil
		self._needs_shield_groups[group.id] = nil
		return
	elseif not is_casualty or group.redistributing then
		return
	end

	for _, u_data in pairs(group.units) do
		if not u_data.tactics_map then
		elseif u_data.tactics_map.shield then
			self._provides_shield_groups[group.id] = group
			self._needs_shield_groups[group.id] = nil
			break
		elseif u_data.tactics_map.shield_cover then
			self._needs_shield_groups[group.id] = group
		end
	end

	if not self._needs_shield_groups[group.id] then
		group = self._groups[next(self._needs_shield_groups)]
		if not group then
			return
		end
	end

	group.redistributing = true

	for _, shield_group in pairs(self._provides_shield_groups) do
		if shield_group.size < shield_group.initial_size then
			for u_key in pairs(group.units) do
				self:_remove_group_member(group, u_key, false)
				self:_add_group_member(shield_group, u_key)

				if shield_group.size >= shield_group.initial_size then
					self._provides_shield_groups[shield_group.id] = nil
				end

				if not self._groups[group.id] or not self._provides_shield_groups[shield_group.id] then
					break
				end
			end

			if not self._groups[group.id] then
				self._needs_shield_groups[group.id] = nil
				break
			end
		end
	end

	group.redistributing = nil

end)

Hooks:PreHook(GroupAIStateBase, "propagate_alert", "propagate_alert_sss", function(self, alert_data)
	if alert_data[1] == "bullet" and alert_data[3] then
		alert_data[3] = math.max(alert_data[3], 200)
	end
end)
