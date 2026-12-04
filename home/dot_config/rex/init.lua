-- Rex configuration, migrated from zellij and Ghostty.
-- zellij (~/.config/zellij/config.kdl) defines no keybinds block and no
-- clear-defaults, so it adds no bindings. The Ghostty bindings have no Rex
-- counterpart to write. Rex's default bindings stay in effect, including
-- cmd+k for the session picker.

-- Home-row navigation, like zellij's alt+hjkl.
-- Panes: alt+h/j/k/l focuses the pane in that direction.
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "pane.focus", { direction = "right" })
-- Tabs: alt+shift+h/l goes to the previous/next tab.
rex.bind("alt+shift+h", "client.tab.previous")
rex.bind("alt+shift+l", "client.tab.next")
-- alt+r renames the current tab.
rex.bind("alt+r", "client.tab.rename")
-- alt+w goes to the next pane, in any session, whose agent is blocked on you or finished (next_waiting.lua).
require("next_waiting")
rex.bind("alt+w", "next_waiting")

-- Leave Claude Code to Rexume (run_onchange_after_install-rexume.sh), which brings a conversation back with its
-- last model and effort and continues a cut-off turn; Rex's own resume rule would reopen it with less. Rex servers
-- before preview.23 have no rex.set (and Rexume needs preview.23 anyway).
if rex.set then rex.set("resume.trust.claude", false) end
