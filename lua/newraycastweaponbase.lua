Hooks:PreHook(NewRaycastWeaponBase, "_fire_raycast", "_fire_raycast_sss", function(self)
	self._hit_through_object = nil
end)

Hooks:PostHook(NewRaycastWeaponBase, "get_damage_falloff", "get_damage_falloff_sss", function(self, damage, hit)
	self._hit_through_object = self._hit_through_object or hit.unit:in_slot(self.wall_mask) or hit.unit:in_slot(self.shield_mask)
	if self._hit_through_object then
		return Hooks:GetReturn() * 0.25
	end
end)

function NewRaycastWeaponBase:_get_spread_from_number(unit, current_state, spread_mod)
	local spread = self:_get_spread_indices(current_state)
	local offset = (current_state._moving and 1 or 0.5) * (current_state:in_steelsight() and 0.25 or 1)
	return math.max((spread + offset) * spread_mod - offset, 0)
end

function NewRaycastWeaponBase:_get_spread_from_table(unit, current_state, spread_mod)
	local spread_x, spread_y = self:_get_spread_indices(current_state)
	local offset = (current_state._moving and 1 or 0.5) * (current_state:in_steelsight() and 0.25 or 1)
	return math.max((spread_x + offset) * spread_mod[1] - offset, 0), math.max((spread_y + offset) * spread_mod[2] - offset, 0)
end
