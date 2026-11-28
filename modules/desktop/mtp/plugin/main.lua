-- mtp.yazi: mount/unmount MTP (Android) devices through the `mtp` shell script
-- (gvfs + gvfsd-fuse). M mounts the phone and jumps into it, M then u unmounts.

local M = {}

local function notify(text, level)
	ya.notify({ title = "mtp", content = text, level = level, timeout = 4 })
end

local current_cwd = ya.sync(function()
	return tostring(cx.active.current.cwd)
end)

local save_cwd = ya.sync(function(state)
	state.prev_cwd = tostring(cx.active.current.cwd)
end)

local get_prev_cwd = ya.sync(function(state)
	return state.prev_cwd
end)

local function run(args)
	local child, err = Command("mtp"):args(args):stdout(Command.PIPED):stderr(Command.PIPED):spawn()
	if not child then
		return nil, err
	end
	local out, err2 = child:wait_with_output()
	if not out then
		return nil, err2
	end
	return out
end

local function fail(out, err)
	local text = err
	if out and out.stderr ~= nil and out.stderr ~= "" then
		text = out.stderr
	end
	notify(text or "command failed", "error")
end

M.entry = function(_, job)
	local action = job.args[1] or "mount"

	if action == "mount" then
		save_cwd()
		local out, err = run({ "mount" })
		if not out or not out.status.success then
			fail(out, err)
			return
		end
		local path = (out.stdout or ""):gsub("%s+", "")
		if path == "" then
			notify("mounted but no path was returned", "error")
			return
		end
		ya.mgr_emit("cd", { path })
	elseif action == "unmount" then
		local out, err = run({ "umount" })
		if not out or not out.status.success then
			fail(out, err)
			return
		end
		notify("unmounted", "info")
		-- jump out of the now-dead mount point
		if current_cwd():find("/gvfs/mtp:", 1, true) then
			local fallback = get_prev_cwd() or os.getenv("HOME") or "~"
			ya.mgr_emit("cd", { fallback })
		end
	end
end

return M
