-- Rex configuration — tmux-compatible keybindings (prefix: Ctrl+b)

local prefix = "ctrl+b>"

-- Sessions (tmux session switching)
rex.bind(prefix .. "s", "session.switch")
rex.bind(prefix .. "shift+9", "session.previous") -- (
rex.bind(prefix .. "shift+0", "session.next") -- )
rex.bind(prefix .. ",", "session.rename")

-- Tabs (tmux windows)
rex.bind(prefix .. "c", "client.tab.new")
rex.bind(prefix .. "p", "client.tab.previous")
rex.bind(prefix .. "shift+7", "client.tab.close") -- &
for i = 1, 9 do
	rex.bind(prefix .. i, "client.tab.goto", { index = i })
end

-- Pane navigation (Colemak-DH: mnei = left/down/up/right; prefix + mnei or Option/Alt + mnei)
rex.bind(prefix .. "m", "pane.focus.left")
rex.bind(prefix .. "n", "pane.focus.down")
rex.bind(prefix .. "e", "pane.focus.up")
rex.bind(prefix .. "i", "pane.focus.right")

rex.bind("alt+m", "pane.focus.left")
rex.bind("alt+n", "pane.focus.down")
rex.bind("alt+e", "pane.focus.up")
rex.bind("alt+i", "pane.focus.right")

-- Move panes (Option/Alt + Shift + mnei)
rex.bind("alt+shift+m", "pane.move.left")
rex.bind("alt+shift+n", "pane.move.down")
rex.bind("alt+shift+e", "pane.move.up")
rex.bind("alt+shift+i", "pane.move.right")

-- Pane resizing mode (tmux-style repeatable resize; hold or repeat m/n/e/i or Shift+M/N/E/I, Esc/Enter/q to exit)
rex.mode("resize", { exclusive = true })

rex.bind(prefix .. "shift+m", "client.mode.enter", { name = "resize" })
rex.bind(prefix .. "shift+n", "client.mode.enter", { name = "resize" })
rex.bind(prefix .. "shift+e", "client.mode.enter", { name = "resize" })
rex.bind(prefix .. "shift+i", "client.mode.enter", { name = "resize" })

rex.bind("resize/m", "pane.resize", { direction = "left", amount = 5 })
rex.bind("resize/n", "pane.resize", { direction = "down", amount = 5 })
rex.bind("resize/e", "pane.resize", { direction = "up", amount = 5 })
rex.bind("resize/i", "pane.resize", { direction = "right", amount = 5 })

-- Pane zoom, close & copy mode
rex.bind(prefix .. "z", "pane.zoom")
rex.bind(prefix .. "x", "pane.close")
rex.bind(prefix .. "[", "pane.copy_mode.enter")

-- Reload config
rex.bind(prefix .. "r", "client.config.reload")

local function resolve_fish()
	local env_shell = os.getenv("SHELL")
	if env_shell and env_shell:match("fish$") then
		return env_shell
	end
	for _, candidate in ipairs({ "/opt/homebrew/bin/fish", "/usr/local/bin/fish", "/usr/bin/fish" }) do
		local f = io.open(candidate, "r")
		if f then
			f:close()
			return candidate
		end
	end
	local r = rex.exec({ "which", "fish" }, { timeout = 2 })
	if r and r.ok and r.stdout then
		local found = r.stdout:match("([^\r\n]+)")
		if found and found ~= "" then
			return found
		end
	end
	return env_shell or "fish"
end

-- Open project from ~/Documents/workspaces or ~/Documents/labs
rex.action({
	name = "open_project",
	title = "Open project",
	description = "Open a project from workspaces or labs in a new window",
	run = function()
		local home = os.getenv("HOME")
		local roots = {
			{ path = home .. "/Documents/workspaces", label = "workspaces" },
			{ path = home .. "/Documents/labs", label = "labs" },
		}

		local items = {}
		for _, root in ipairs(roots) do
			local r = rex.exec(
				{ "find", root.path, "-mindepth", "1", "-maxdepth", "1", "-type", "d", "-not", "-name", ".*" },
				{ timeout = 5 }
			)
			if r and r.ok and r.stdout then
				for dir in r.stdout:gmatch("[^\r\n]+") do
					local name = dir:match("([^/]+)$")
					if name then
						table.insert(items, {
							id = dir,
							title = name,
							subtitle = "~/Documents/" .. root.label .. "/" .. name,
							detail = root.label,
							icon = "folder",
						})
					end
				end
			end
		end

		table.sort(items, function(a, b)
			return a.title:lower() < b.title:lower()
		end)

		local dir = rex.ui.pick({
			title = "Open project",
			placeholder = "Filter projects",
			items = items,
		})
		if dir == nil then
			return
		end

		local name = dir:match("([^/]+)$") or "project"
		local shell = resolve_fish()

		local res, err = rex.call("session.create", {
			label = name,
			initial_windows = {
				{
					window_label = "nvim",
					layout = rex.layout.block({
						flavor = "com.superlogical.terminal.shell",
						options = {
							cwd = dir,
							command = { shell, "-ic", "nvim; exec " .. shell },
						},
					}),
				},
			},
		})
		if not res then
			error(err)
		end

		rex.client.queue("session.select", { session_id = res.session_id })
	end,
})

rex.bind(prefix .. "o", "open_project")
