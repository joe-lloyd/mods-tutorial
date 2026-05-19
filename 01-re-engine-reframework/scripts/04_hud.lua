-- Lesson 04: HUD-style bar drawn directly to screen.

local config = {
    x = 0.5,
    y = 0.85,
    width = 240,
    height = 18,
}

local hp_now, hp_max = 0, 1

local function update_hp()
    local pm = sdk.get_managed_singleton("app.ropeway.PlayerManager")
    if not pm then return end
    local player = pm:call("get_CurrentPlayer")
    if not player then return end
    local hp_ctrl = player:call("getComponent(System.Type)",
        sdk.typeof("app.ropeway.player.HitPointController"))
    if not hp_ctrl then return end
    hp_now = hp_ctrl:get_field("_CurrentHitPoint") or 0
    hp_max = hp_ctrl:get_field("_DefaultHitPoint") or 1
end

local function lerp_color(t)
    local r = math.floor((1 - t) * 255)
    local g = math.floor(t * 200)
    return 0xFF000000 + r + (g * 256)
end

re.on_frame(function()
    update_hp()
    if hp_max <= 0 then return end

    local size = imgui.get_display_size()
    local sw, sh = size.x, size.y
    local x = sw * config.x - config.width / 2
    local y = sh * config.y
    local t = math.max(0, math.min(1, hp_now / hp_max))

    draw.filled_rect(x, y, config.width, config.height, 0xAA000000)
    draw.filled_rect(x, y, config.width * t, config.height, lerp_color(t))
    draw.outline_rect(x, y, config.width, config.height, 0xFFFFFFFF)
    draw.text(string.format("%d / %d", hp_now, hp_max),
        x + config.width / 2 - 20, y + 1, 0xFFFFFFFF)
end)

re.on_draw_ui(function()
    if imgui.tree_node("Custom HUD") then
        local changed
        changed, config.x      = imgui.slider_float("X",      config.x,      0.0, 1.0, "%.2f")
        changed, config.y      = imgui.slider_float("Y",      config.y,      0.0, 1.0, "%.2f")
        changed, config.width  = imgui.slider_int  ("Width",  config.width,  50, 600)
        changed, config.height = imgui.slider_int  ("Height", config.height, 8,  64)
        imgui.tree_pop()
    end
end)
