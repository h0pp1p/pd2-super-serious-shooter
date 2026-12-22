local function register_special_types(gstate)
	gstate._special_unit_types.sniper = true
end

Hooks:PostHook(GroupAIStateBase, "_init_misc_data", "_init_misc_data_sss", register_special_types)
Hooks:PostHook(GroupAIStateBase, "on_simulation_started", "on_simulation_started_sss", register_special_types)

function GroupAIStateBase:_process_recurring_grp_SO() end

Hooks:PreHook(GroupAIStateBase, "propagate_alert", "propagate_alert_sss", function(self, alert_data)
	if alert_data[1] == "bullet" and alert_data[3] then
		alert_data[3] = math.max(alert_data[3], 200)
	end
end)
