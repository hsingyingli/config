-- Rex config migrated from ~/.tmux.conf and ~/.config/ghostty/config

-- tmux (prefix ctrl+a)
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- repeat mode for tmux `bind -r` bindings
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

rex.bind("repeat/k", "pane.focus", { direction = "up" })
rex.bind("repeat/j", "pane.focus", { direction = "down" })
rex.bind("repeat/h", "pane.focus", { direction = "left" })
rex.bind("repeat/l", "pane.focus", { direction = "right" })

-- Ghostty
rex.bind("cmd+s>n", "client.window.new")

rex.bind("cmd+]", "client.tab.next")
rex.bind("cmd+[", "client.tab.previous")
rex.bind("cmd+s>,", "client.tab.move", { direction = "backward" })
rex.bind("cmd+s>.", "client.tab.move", { direction = "forward" })

rex.bind("cmd+s>v", "pane.split", { direction = "right" })
rex.bind("cmd+s>s", "pane.split", { direction = "down" })

rex.bind("cmd+s>j", "pane.focus", { direction = "down" })
rex.bind("cmd+s>k", "pane.focus", { direction = "up" })
rex.bind("cmd+s>h", "pane.focus", { direction = "left" })
rex.bind("cmd+s>l", "pane.focus", { direction = "right" })

rex.bind("cmd+s>z", "pane.zoom")
rex.bind("cmd+s>e", "pane.balance")

-- cmd+s r enters resize mode: hjkl resizes, esc / enter exits
rex.mode("resize", { exclusive = true })
rex.bind("cmd+s>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/enter", "client.mode.exit")

rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })

-- Repo picker: choose a repo under ~/github, then switch to its session,
-- creating one that starts in the repo if it does not exist yet (like tmux sessions per repo).
local HOME = os.getenv("HOME")
local REX = HOME .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
local REX_SERVER = "unix://" .. HOME .. "/Library/Application%20Support/rex/server.sock"
local REPO_ROOT = HOME .. "/github"

local function rex_cli(args)
  local argv = { REX, "-S", REX_SERVER }
  for _, a in ipairs(args) do argv[#argv + 1] = a end
  return rex.exec(argv, { timeout = 10 })
end

rex.action{
  name = "open_repo",
  title = "Open Repo Session…",
  description = "Pick a repo under ~/github and switch to its session, creating it if needed.",
  category = "Session",
  keywords = "repo project session tmux",
  run = function(ctx, args)
    local ls = rex.exec({ "/usr/bin/find", REPO_ROOT, "-mindepth", "1", "-maxdepth", "1", "-type", "d", "-not", "-name", ".*" })
    local items = {}
    if ls and ls.ok then
      for path in ls.stdout:gmatch("[^\n]+") do
        items[#items + 1] = { id = path, title = path:match("([^/]+)$"), subtitle = path, icon = "folder" }
      end
    end
    table.sort(items, function(a, b) return a.title:lower() < b.title:lower() end)

    local dir = rex.ui.pick{
      title = "Open Repo",
      placeholder = "Repo under ~/github, or type a path",
      items = items,
      allow_other = true,
    }
    if dir == nil then return end
    if type(dir) == "table" then
      dir = dir.text:gsub("^~", HOME)
    end
    local label = dir:gsub("/+$", ""):match("([^/]+)$")
    if not label or label == "" then return end

    -- Reuse an existing session with this label.
    local session_id
    local list = rex_cli({ "ls", "--json" })
    if list and list.ok then
      for id, l in list.stdout:gmatch('"session_id"%s*:%s*"([^"]+)"%s*,%s*"label"%s*:%s*"([^"]*)"') do
        if l == label then session_id = id break end
      end
    end

    if not session_id then
      local created = rex_cli({ "new", label, "--cwd", dir, "--json" })
      if not (created and created.ok) then
        error("rex new failed: " .. ((created and created.stderr) or "did not run"))
      end
      session_id = created.stdout:match('"session_id"%s*:%s*"([^"]+)"')
    end

    if session_id then
      rex.client.queue("session.select", { session_id = session_id })
    end
  end,
}
rex.bind("cmd+s>p", "open_repo")

-- cmd+enter toggles full screen, as in Ghostty (replaces Rex's pane.split.auto default)
rex.bind("cmd+enter", "client.window.fullscreen.toggle")
