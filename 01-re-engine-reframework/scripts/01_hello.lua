-- Lesson 01: minimal REFramework script.
-- Drop into <game>/reframework/autorun/ and use "Reset Scripts" in REFramework.

log.info("[hello.lua] loaded")

re.on_frame(function()
    -- runs every frame; keep work tiny
end)

re.on_draw_ui(function()
    imgui.text("Hello from hello.lua")
end)
