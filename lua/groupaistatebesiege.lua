GroupAIStateBesiege._MAX_SIMULTANEOUS_SPAWNS = 6

function GroupAIStateBesiege:_check_spawn_phalanx() end

Hooks:PreHook(GroupAIStateBesiege, "_upd_groups", "_upd_groups_sss", function(self)
	local function needs_shield(group)
		if not group.has_spawned then
			return false
		end
		local want_shield = false
		for _, u_data in pairs(group.units) do
			if not u_data.tactics_map then
			elseif u_data.tactics_map.shield then
				return false
			elseif u_data.tactics_map.shield_cover then
				want_shield = true
			end
		end
		return want_shield
	end

	local function in_area(unit, area)
		local nav_seg = unit:movement():nav_tracker():nav_segment()
		if area.nav_segs[nav_seg] then
			return true
		end
		for _, v in pairs(area.neighbours) do
			if v.nav_segs[nav_seg] then
				return true
			end
		end
	end

	local function get_shield_group(u_data, grp_objective)
		local my_area = self:get_area_from_nav_seg_id(u_data.unit:movement():nav_tracker():nav_segment())
		for _, group in pairs(self._groups) do
			if group.has_spawned and group.size < math.max(group.initial_size, 3) and (not grp_objective or not group.objective or grp_objective.type == group.objective.type) then
				for _, s_data in pairs(group.units) do
					if s_data.tactics_map and s_data.tactics_map.shield and in_area(s_data.unit, my_area) then
						return group
					end
				end
			end
		end
	end

	for _, group in pairs(self._groups) do
		if needs_shield(group) then
			for u_key, u_data in pairs(group.units) do
				local shield_group = get_shield_group(u_data, group.objective)
				if shield_group then
					self:_remove_group_member(group, u_key, false)
					self:_add_group_member(shield_group, u_key)
					if not self._groups[group.id] then
						break
					end
				end
			end
		end
	end
end)

Hooks:PostHook(GroupAIStateBesiege, "assign_enemy_to_group_ai", "assign_enemy_to_group_ai_sss", function(self, unit)
	local u_data = self._police[unit:key()]
	if not u_data or not unit:base().has_tag then
		return
	end

	u_data.tactics = u_data.tactics or {}
	u_data.tactics_map = u_data.tactics_map or {}
	unit:brain()._logic_data.tactics = u_data.tactics_map

	if unit:base():has_tag("shield") or unit:base():has_tag("tank") then
		table.insert(u_data.tactics, "shield")
		u_data.tactics_map.shield = true
	elseif not unit:base():has_tag("spooc") and not unit:base():has_tag("taser") then
		table.insert(u_data.tactics, "shield_cover")
		u_data.tactics_map.shield_cover = true
	end
end)
