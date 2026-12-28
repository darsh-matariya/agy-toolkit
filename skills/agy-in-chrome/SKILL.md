---
name: agy-in-chrome
description: Do a task in the user's own Chrome (their logins and profiles) visibly, like Claude in Chrome - a new background tab with a blue border, an "Antigravity is working here" label with a Stop button, and a cursor that moves and ripples on each click. Selects the correct Chrome profile automatically, or asks with Connect / Ignore tabs. Use when the user asks to do something "in my Chrome", "in my browser", in a site where they are logged in (admin panels, documents, email, dashboards), or says "agy in chrome" / "do it in chrome". For plain page reads, screenshots or debugging in a separate browser, use chrome-devtools.
user-invocable: true
argument-hint: "task to do in your Chrome"
---

# Antigravity in Chrome

This skill drives the user's everyday Chrome through a local chrome-devtools-mcp bridge (`--autoConnect`).
It adds a visible layer on the work tab. It does not use an extension.

## First use

- Needs `node`, `jq`, `python3` and Chrome 144 or later on macOS.
- The user must turn on `chrome://inspect/#remote-debugging` once, and click **Allow** when Chrome asks. Chrome asks only when the bridge starts.
- If `agy_start` gives `Operation not permitted` on the Chrome files, the Antigravity terminal sandbox is on. Tell the user to turn off the terminal sandbox in Antigravity settings. Do not ask for Full Disk Access.

## Start

Run every step through the helper. `<skill dir>` is the folder of this SKILL.md. Each shell call is new, so source it each time:

```bash
source "<skill dir>/scripts/agy.sh"
agy_start "<task in a few words>" "<start url>" ["<site prefix>"]
```

- `site prefix` selects the profile. It is a host or host+path, for example `example.com/path`. If you do not give it, the skill uses the start URL.
- The output gives `pageId=<n> profile=<name> (<reason>)`. Tell the user which profile you use and why, in one line.
- Chrome asks "Allow remote debugging?" only when the bridge starts. Never start, stop or restart the bridge yourself.

## How the skill selects the profile

`profiles.py` matches the open tabs with the session file of each profile, then reads the History of each open profile (last 30 days).

| Result | Action |
|---|---|
| 1 profile has a tab open on the site | Use that profile. The tab opens in its window. |
| 2 or more profiles have a tab open on the site | Ask: a "Connect / Ignore" tab opens in each of these profiles. |
| No open tab, 1 profile visited the site | Use that profile. |
| No open tab, 2 or more visited | Ask. |
| No profile used the site | Open a background tab in the recent profile (the window that had focus last). |

When it asks, `agy_start` waits up to 120 seconds (`AGY_ASK_SECS`). The first Connect click wins. The other choice tabs close. If all are ignored or there is no answer, `agy_start` fails. Then ask the user in chat which profile to use, and run `agy_start` again with a more exact `site prefix`.

## Act

| Function | What it does |
|---|---|
| `agy_snap [file]` | Snapshot to a file (default `~/.cache/agy/snap.txt`). Grep it for uids. Never print the full file. |
| `agy_click <uid>` | Moves the cursor to the element, shows a ripple, then clicks. |
| `agy_fill <uid> "<value>"` | Moves the cursor, then fills the field. |
| `agy_type "<text>" [Enter]` / `agy_key <key>` | Types text or presses a key (`Enter`, `Meta+A`). |
| `agy_nav "<url>"` / `agy_wait "<text>"` | Goes to a URL / waits up to 20 s for text. |
| `agy_status "<short step>"` | Shows the current step in the label. |
| `agy_shot [file]` | Screenshot (default `~/.cache/agy/shot.png`). Use it for charts and canvas only. |
| `agy_done` | Removes the layer and closes the work tab. |
| `agy_fail "<reason>"` | Shows a red label and keeps the tab open, so the user can see the problem. |

For other tools, call `cdt <tool> '<json>'` with `"pageId":$(_agy_pid)`. Useful tools: `evaluate_script` (`function`, `args`), `handle_dialog` (`action`), `upload_file` (`uid`, `filePaths`), `hover` (`uid`), `wait_for` (`text` array).

Put 3 to 5 actions in one shell call when you know the uids. This makes the task faster and uses fewer tokens. Take a new snapshot after each navigation, because uids change.

## Rules

- **Stop:** if a function prints `STOPPED`, the user clicked Stop. Do not continue. Do not call `agy_done`. Tell the user that you stopped.
- **Ask first** in chat before an action that buys, pays, sends, posts, publishes, deletes, or changes settings or permissions. Reading and searching do not need a question.
- **Do not touch the user's tabs.** The skill only runs `window.open` in one tab of the selected profile. Do all the work in the work tab.
- **End every task:** `agy_done` when the task is complete, `agy_fail "<reason>"` when it fails.
- Never solve or bypass a CAPTCHA or a "verify you are human" check. Use `agy_fail "human check"` and tell the user.
- One task at a time. The bridge serves one session.

## Limits

- Chrome shows "Chrome is being controlled by automated test software" while the bridge is connected. The skill cannot hide it.
- When the profile is not the recent one, the work tab opens with `window.open`, so it becomes the active tab in that profile's window.
- In a cross-origin iframe the cursor does not move. The click still works.
- The layer goes away when a page loads. Each `agy_*` function adds it again, so it can be missing for a short time during a load.
- The layer appears in screenshots. Snapshots do not include it.
