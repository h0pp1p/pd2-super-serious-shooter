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

	local function is_valid_shield_group(group, team, objective, area)
		if not group.has_spawned or group.size >= math.max(group.initial_size, 3) then
			return false
		elseif team and group.team.id ~= team.id and not group.team.friends[team.id] and not team.friends[group.team.id] then
			return false
		elseif objective and group.objective and objective.type ~= group.objective.type then
			return false
		end
		for _, s_data in pairs(group.units) do
			if s_data.tactics_map and s_data.tactics_map.shield then
				local nav_seg = s_data.unit:movement():nav_tracker():nav_segment()
				if area.nav_segs[nav_seg] then
					return true
				end
				for _, v in pairs(area.neighbours) do
					if v.nav_segs[nav_seg] then
						return true
					end
				end
			end
		end
	end

	local function get_shield_group(u_data, objective)
		local area = self:get_area_from_nav_seg_id(u_data.unit:movement():nav_tracker():nav_segment())
		local team = u_data.unit:movement():team()
		for _, group in pairs(self._groups) do
			if is_valid_shield_group(group, team, objective, area) then
				return group
			end
		end
	end

	for _, group in pairs(self._groups) do
		if needs_shield(group) then
			for u_key, u_data in pairs(group.units) do
				if u_data.tactics_map and u_data.tactics_map.shield_cover then
					local shield_group = get_shield_group(u_data, group.objective)
					if shield_group then
						self:_remove_group_member(group, u_key, false)
						self:_add_group_member(shield_group, u_key)
						self:set_enemy_assigned(shield_group.objective and shield_group.objective.area, u_key)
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
