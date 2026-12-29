-- The home button in the top bar: hides every window to show the desktop. Press it again and
-- they come back exactly as they were. (The button is in config/waybar/config.jsonc)
--
-- Hyprland can't minimize windows, so this goes to an empty workspace and back. If you open
-- something while you're there, your other windows are still in their own workspace:
-- Super + number, Ctrl + Super + arrows or a 3-finger swipe takes you to them.

local came_from = {}   -- the workspace you left on each screen

local function has_windows(workspace)
    if not workspace or not workspace.name then return false end   -- it doesn't exist anymore
    for _, window in ipairs(workspace:get_windows()) do
        -- Pinned windows (Picture-in-Picture) follow you to every workspace, so they don't count
        if window.mapped and not window.pinned then return true end
    end
    return false
end

-- Global (not local), so the bar can run it with:  hyprctl eval 'show_desktop()'
function show_desktop()
    local screen = hl.get_active_monitor()
    local here   = screen and screen.active_workspace
    if not here then return end
    local busy   = has_windows(here)

    -- The scratchpad covers the desktop too. If there was nothing else, closing it is enough
    local scratchpad = screen.active_special_workspace
    if scratchpad then
        local name = scratchpad.name:gsub("^special:", "")
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
        if not busy then return end
    end

    if busy then
        came_from[screen.name] = here
        local free = 1
        while hl.get_workspace(free) do free = free + 1 end
        hl.dispatch(hl.dsp.focus({ workspace = free }))
        return
    end

    -- Already on an empty desktop: go back, or to any workspace of this screen that has windows
    local back = came_from[screen.name]
    if not has_windows(back) then
        back = nil
        for _, workspace in ipairs(hl.get_workspaces()) do
            local its_screen = workspace.monitor
            if not workspace.special and its_screen and its_screen.name == screen.name and has_windows(workspace) then
                back = workspace
            end
        end
    end
    if back then hl.dispatch(hl.dsp.focus({ workspace = back })) end
end
