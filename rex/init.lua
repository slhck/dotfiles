-- Rex config. Rex for Mac runs actions from the init.lua of its own bundled
-- server, so this file matters on the Mac, even for remote sessions.

local code_paths = {
  "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code",
  "/opt/homebrew/bin/code",
  "/usr/local/bin/code",
  "/usr/bin/code",
}

-- Rex host labels whose SSH alias differs from the label.
local ssh_targets = {}

local function find_code()
  for _, path in ipairs(code_paths) do
    local f = io.open(path, "r")
    if f then
      f:close()
      return path
    end
  end
  return nil
end

local function local_host_name()
  local r = rex.exec({ "/bin/hostname", "-s" }, { timeout = 5 })
  if r and r.ok then return (r.stdout:gsub("%s+$", "")) end
  return nil
end

-- Opens the focused terminal's directory in VS Code on this computer. For a
-- block on a remote Rex host, VS Code connects to it through Remote-SSH.
rex.action{
  name = "open_in_vscode",
  title = "Open in VS Code",
  description = "Open the focused terminal's directory in VS Code, over Remote-SSH for remote hosts",
  run = function(ctx, args)
    if not ctx.block_id then error("No focused terminal", 0) end

    local process = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    local dir = (process.foreground and process.foreground.cwd)
      or (process.child and process.child.cwd)
    if not dir or dir == "" then error("Cannot tell the terminal's directory", 0) end

    local code = find_code()
    if not code then error("VS Code command not found", 0) end

    local argv = { code, "--new-window" }
    local server = ctx.server
    if server and server ~= "" and server ~= "local" and server ~= local_host_name() then
      table.insert(argv, "--remote")
      table.insert(argv, "ssh-remote+" .. (ssh_targets[server] or server))
    end
    table.insert(argv, dir)

    local r, err = rex.exec(argv, { timeout = 20 })
    if r == nil then error(err, 0) end
    if not r.ok then error("VS Code: " .. (r.stderr ~= "" and r.stderr or r.stdout), 0) end
  end,
}
rex.bind("cmd+shift+r", "open_in_vscode")

rex.action{
  name = "switch_to_last_session",
  title = "Switch to Last Session",
  description = "Switch to the most recently focused other session on this host",
  run = function(ctx)
    if not ctx.session_id then return end

    local previous, err = rex.call("focus_history.reverse", {
      not_session_id = ctx.session_id,
    })
    if not previous then error(err, 0) end
    if previous.reversed then
      rex.client.queue("session.select", { session_id = previous.session_id })
    end
  end,
}
rex.bind("cmd+shift+a", "switch_to_last_session")
