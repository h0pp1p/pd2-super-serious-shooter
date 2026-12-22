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
	local mul = current_state:in_steelsight() and 0.05 or 1
	return math.max(spread + spread_mod * mul, 0)
end

function NewRaycastWeaponBase:_get_spread_from_table(unit, current_state, spread_mod)
	local spread_x, spread_y = self:_get_spread_indices(current_state)
	local mul = current_state:in_steelsight() and 0.05 or 1
	return math.max(spread_x + spread_mod[1] * mul, 0), math.max(spread_y + spread_mod[2] * mul, 0)
end
