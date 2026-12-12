local notifications, commands

ya = {
    sync = function(fn) return fn end,
    notify = function(notification) notifications[#notifications + 1] = notification end,
}
ui = { hide = function() return { drop = function() end } end }
Url = function(path) return path end
fs = {
    cha = function(path)
        if path == "missing" then return nil, "not found" end
        return { is_dir = path:match("^dir") ~= nil }
    end,
}
Command = setmetatable({ INHERIT = 1, NULL = 2 }, {
    __call = function(_, executable)
        local command = { executable = executable, args = {} }
        commands[#commands + 1] = command
        function command:arg(arg) self.args[#self.args + 1] = arg; return self end
        function command:stdin() return self end
        function command:stdout() return self end
        function command:stderr() return self end
        function command:spawn() return { wait = function() end } end
        return command
    end,
})

local plugin = dofile("main.lua")

local function run(tabs, tool)
    notifications, commands = {}, {}
    local indexed = setmetatable({}, {
        __len = function() return #tabs end,
        __index = function(_, i) return tabs[i] end,
    })
    cx = { tabs = indexed, active = tabs[1] }
    plugin.entry(nil, { args = { tool or "meld" } })
end

local function tab(...)
    local selected = {}
    for _, path in ipairs({ ... }) do
        selected[#selected + 1] = { url = path }
    end
    return { selected = selected }
end

local function assert_args(expected)
    local args = commands[1].args
    local actual = {}
    for _, arg in ipairs(args) do actual[arg] = true end
    assert(#args == #expected)
    for _, arg in ipairs(expected) do assert(actual[arg], "missing argument: " .. arg) end
end

run({ tab("file1", "file2") })
assert_args({ "-f", "meld", "file1", "file2" })

run({ tab("file1"), tab("file2") })
assert_args({ "-f", "meld", "file1", "file2" })

run({ tab("dir1"), tab(), tab("dir2", "dir3") }, "tmeld")
assert(commands[1].executable == "tmeld")
assert_args({ "dir1", "dir2", "dir3" })

run({ tab("file1"), tab("file1", "file2") })
assert_args({ "-f", "meld", "file1", "file2" })

run({ tab("file1"), tab("file1") })
assert(#commands == 0 and notifications[1].content:match("currently: 1"))

run({ tab("file1", "file2"), tab("file3", "file4") })
assert(#commands == 0 and notifications[1].content:match("currently: 4"))

run({ tab("file1"), tab("dir1") })
assert(#commands == 0 and notifications[1].content:match("Cannot mix"))

run({ tab("missing"), tab("file1") })
assert(#commands == 0 and notifications[1].content:match("Cannot access"))

print("All tests passed")
