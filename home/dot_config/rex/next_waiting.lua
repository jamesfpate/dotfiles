-- next_waiting: go to the next pane, in any session, whose program is waiting for you.
--
-- "Waiting" comes from the Program Status Protocol (OSC 7501), which Claude Code and other agents report: `blocked`
-- (asking for permission, an answer or a login), `done` (finished its turn; Claude Code stays `done` until your next
-- prompt), and `error`. Blocked panes come first: while any pane is blocked, the action cycles through those only.
-- Otherwise it cycles through done and error panes. Order is the session list, then tab order, then pane order,
-- starting after the focused pane and wrapping around.
--
-- Run it with its key (bound in init.lua), from the command palette ("Next Waiting Pane"), or `rex do next_waiting`.
-- `rex do next_waiting dry_run=true` only reports which pane it would go to; `list=true` lists every waiting pane.

local TERMINAL = "com.superlogical.terminal"
local URGENT = { blocked = true }
local WAITING = { blocked = true, done = true, error = true }

-- A session's view. An action can only read sessions its connection is attached to, and attaching returns the view.
local function session_view(session_id)
  local view = rex.session.view{ session_id = session_id }
  if view then return view end
  local attached, err = rex.call("session.attach", { session_id = session_id })
  if attached then return attached.view end
  return nil, err
end

-- The most pressing state among a terminal's status records (a program can report several, such as subagents).
local function pane_state(session_id, block_id)
  local status = rex.block.call(TERMINAL, "program_status", { session_id = session_id, block_id = block_id })
  local best
  for _, record in ipairs(status and status.records or {}) do
    if URGENT[record.state] then return record.state end
    if WAITING[record.state] then best = best or record.state end
  end
  return best
end

-- Every terminal pane on the server, in order, with its state.
local function all_panes()
  local panes = {}
  local list, err = rex.call("session.list")
  if not list then error("can't list sessions: " .. tostring(err), 0) end
  for _, session in ipairs(list.sessions or {}) do
    local view = session_view(session.session_id)
    for _, window in ipairs(view and view.windows or {}) do
      for _, layer in ipairs(window.layers or {}) do
        for _, block in ipairs(layer.blocks or {}) do
          if block.creator_name == TERMINAL then
            panes[#panes + 1] = {
              session_id = session.session_id,
              session = session.label,
              window_id = window.window_id,
              tab = window.label,
              block_id = block.block_id,
              state = pane_state(session.session_id, block.block_id),
            }
          end
        end
      end
    end
  end
  return panes
end

-- The first pane after `current` (wrapping, never `current` itself) whose state is in `states`.
local function next_after(panes, current, states)
  local start = 0
  for i, pane in ipairs(panes) do
    if pane.block_id == current then start = i break end
  end
  for step = 1, #panes do
    local pane = panes[(start + step - 1) % #panes + 1]
    if pane.block_id ~= current and states[pane.state] then return pane end
  end
end

rex.action{
  name = "next_waiting",
  title = "Next Waiting Pane",
  description = "Go to the next pane, in any session, whose program is blocked on you or has finished.",
  keywords = "agent claude blocked done inbox attention status",
  args = { dry_run = "boolean?", list = "boolean?" },
  run = function(ctx, args)
    local panes = all_panes()
    if args.list then
      local waiting = {}
      for _, pane in ipairs(panes) do
        if pane.state then
          waiting[#waiting + 1] = { state = pane.state, session = pane.session, tab = pane.tab, block_id = pane.block_id }
        end
      end
      return { panes = #panes, waiting = waiting }
    end
    local target = next_after(panes, ctx.block_id, URGENT) or next_after(panes, ctx.block_id, WAITING)
    if not target then return { found = false } end
    local result = {
      found = true, state = target.state, session = target.session, tab = target.tab, block_id = target.block_id,
    }
    if args.dry_run then return result end

    -- Focus the pane within its session, then have the app show that session and tab: the app picks its own tab, so
    -- the server's focus alone doesn't move it, even within the session on screen.
    local _, err = rex.session.focus_block{ session_id = target.session_id, block_id = target.block_id }
    if err then error("can't focus the pane: " .. tostring(err), 0) end
    rex.client.queue("session.select", { session_id = target.session_id, window_id = target.window_id })
    rex.log("next_waiting: " .. tostring(ctx.origin) .. " -> " .. target.state .. " " .. tostring(target.tab))
    return result
  end,
}
