local get_selected_paths = ya.sync(function()
    local paths, seen = {}, {}

    for i = 1, #cx.tabs do
        for _, item in pairs(cx.tabs[i].selected) do
            local path = tostring(item.url or item)
            if not seen[path] then
                paths[#paths + 1] = path
                seen[path] = true
            end
        end
    end

    return paths
end)

local function notify(msg, level)
    ya.notify({
        title = "Meld",
        content = msg,
        timeout = 3,
        level = level or "warn",
    })
end

return {
    entry = function(_, job)
        local tool = (job and job.args and job.args[1]) or "meld"

        if tool ~= "meld" and tool ~= "tmeld" then
            notify("Unsupported tool: " .. tostring(tool), "error")
            return
        end

        local paths = get_selected_paths()
        local count = #paths

        if count < 2 or count > 3 then
            notify("Select 2/3 files or folders (currently: " .. count .. ")", "warn")
            return
        end

        local dirs, files = 0, 0

        for _, p in ipairs(paths) do
            local cha, err = fs.cha(Url(p), true)

            if not cha then
                notify("Cannot access '" .. p .. "': " .. tostring(err), "error")
                return
            end

            if cha.is_dir then
                dirs = dirs + 1
            else
                files = files + 1
            end
        end

        if dirs > 0 and files > 0 then
            notify("Cannot mix files (" .. files .. ") and folders (" .. dirs .. ")", "warn")
            return
        end

        if tool == "tmeld" then
            local hide = ui.hide or ya.hide
            local permit = hide and hide()
            local cmd = Command("tmeld")
                :stdin(Command.INHERIT)
                :stdout(Command.INHERIT)
                :stderr(Command.INHERIT)

            for _, p in ipairs(paths) do
                cmd = cmd:arg(p)
            end

            local child, err = cmd:spawn()

            if child then
                child:wait()
            end

            if permit then
                permit:drop()
            end

            if not child then
                notify("Failed to launch 'tmeld': " .. tostring(err), "error")
            end
        else
            local cmd = Command("setsid")
                :arg("-f")
                :arg("meld")
                :stdin(Command.NULL)
                :stdout(Command.NULL)
                :stderr(Command.NULL)

            for _, p in ipairs(paths) do
                cmd = cmd:arg(p)
            end

            local child, err = cmd:spawn()

            if not child then
                notify("Failed to launch 'Meld': " .. tostring(err), "error")
                return
            end

            child:wait()
        end
    end,
}
