-- Lesson 02: standalone ImGui window with stateful widgets.

local state = {
    open = true,
    show_extra = false,
    speed = 1.0,
    click_count = 0,
}

re.on_frame(function()
    if not state.open then return end

    local visible, opened = imgui.begin_window("My HUD", state.open, 0)
    state.open = opened
    if visible then
        imgui.text(string.format("Clicks: %d", state.click_count))

        if imgui.button("Click me") then
            state.click_count = state.click_count + 1
        end

        local changed, new_val = imgui.checkbox("Show extra", state.show_extra)
        if changed then state.show_extra = new_val end

        if state.show_extra then
            imgui.indent(12)
            local s_changed, s_val = imgui.slider_float("Speed", state.speed, 0.0, 5.0, "%.2f")
            if s_changed then state.speed = s_val end
            imgui.unindent(12)
        end
    end
    imgui.end_window()
end)
