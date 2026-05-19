-- Lesson 03: read player HP from RE2R's managed objects.

local hp_now, hp_max = nil, nil

local function update_hp()
    local pm = sdk.get_managed_singleton("app.ropeway.PlayerManager")
    if not pm then return end

    local player = pm:call("get_CurrentPlayer")
    if not player then return end

    local hp_ctrl = player:call("getComponent(System.Type)",
        sdk.typeof("app.ropeway.player.HitPointController"))
    if not hp_ctrl then return end

    hp_now = hp_ctrl:call("get_CurrentHitPoint") or hp_ctrl:get_field("_CurrentHitPoint")
    hp_max = hp_ctrl:get_field("_DefaultHitPoint")
end

re.on_frame(function()
    update_hp()

    local visible = imgui.begin_window("Player HP", true, 0)
    if visible then
        imgui.text(string.format("HP: %s / %s", tostring(hp_now), tostring(hp_max)))
        if type(hp_now) == "number" and type(hp_max) == "number" and hp_max > 0 then
            imgui.progress_bar(hp_now / hp_max, nil,
                string.format("%d/%d", hp_now, hp_max))
        end
    end
    imgui.end_window()
end)
