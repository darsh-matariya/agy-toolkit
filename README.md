# agy-in-chrome

An [Antigravity](https://antigravity.google) plugin that lets the agent work **visibly in your own Chrome**, like Claude in Chrome. It uses your logins and your profiles. It does not need an extension.

![The agent at work in a Chrome tab: blue border, label "Antigravity is working here" with a Stop button, and the blue cursor](docs/screenshot.png)

## What you see

- The agent opens **a new tab**. It does not change your tabs.
- The tab has a **blue border** and the label **"Antigravity is working here"**, with the current step and a **Stop** button.
- A **blue cursor** moves to each element and shows a ripple before each click.
- When the task is complete, the tab closes. When the task fails, the tab stays open with a red label, so you can see the problem.

## How it selects the Chrome profile

One Chrome process runs all your profiles. The plugin finds the profile that fits the task:

| Result | Action |
|---|---|
| 1 profile has a tab open on the site | Use that profile |
| 2 or more profiles have a tab open on the site | Ask you: a **Connect / Ignore** tab opens in each of these profiles |
| No open tab, 1 profile visited the site in the last 30 days | Use that profile |
| No open tab, 2 or more profiles visited the site | Ask you |
| No profile used the site | Use the profile that you used last |

The plugin reads only local Chrome files (`Local State`, the session files, and a copy of `History`). Nothing goes off your Mac.

## Install

**Antigravity CLI:**

```bash
agy plugin install https://github.com/darsh-matariya/agy-in-chrome
```

The plugin then shows in the Antigravity App and the CLI (**Plugins > Installed**).

**Manual install (no CLI):**

```bash
git clone https://github.com/darsh-matariya/agy-in-chrome ~/.gemini/config/plugins/agy-in-chrome
```

Antigravity finds the new folder automatically.

## Requirements

- macOS (the profile finder reads Chrome files at `~/Library/Application Support/Google/Chrome`)
- Google Chrome 144 or later
- `node` (for `npx`), `jq`, `python3`, `curl`, `perl`

## First-time setup

1. In Chrome, open `chrome://inspect/#remote-debugging` and turn on remote debugging.
2. Start a task. Chrome asks **"Allow remote debugging?"**. Click **Allow**.

Chrome asks only when the local bridge starts. The bridge then stays on, so you do not get the prompt again for each action.

## Use

Ask in chat, or use the slash command:

```text
In my Chrome, get yesterday's gross sales from my Shopify admin
/agy-in-chrome open my tracker sheet and count the rows marked done
```

## Safety rules in the skill

- The agent asks you in chat before it buys, pays, sends, posts, publishes, deletes, or changes settings.
- When you click **Stop**, the agent does not do the next action.
- The agent does not solve CAPTCHAs or "verify you are human" checks. It stops and tells you.
- The agent works only in its own tab.

## How it works

```text
skills/agy-in-chrome/
├── SKILL.md            instructions for the agent
└── scripts/
    ├── cdt.sh          starts a local bridge (supergateway + chrome-devtools-mcp --autoConnect) on port 4330, calls tools with curl
    ├── agy.sh          agy_start, agy_click, agy_fill, agy_type, agy_nav, agy_snap, agy_done, agy_fail
    ├── profiles.py     selects the Chrome profile
    ├── overlay.js      border, label, Stop button, cursor and ripple (Shadow DOM, pointer-events: none)
    └── chooser.js      the Connect / Ignore tab
```

- The agent reads pages as accessibility snapshots saved to a file, and greps only the lines that it needs. This uses fewer tokens than screenshots.
- The visible layer is added again after each page load. Page snapshots do not include it.
- To open a tab in a specific profile, the plugin runs `window.open` in one tab of that profile.

## Limits

- Chrome shows the bar "Chrome is being controlled by automated test software" while the bridge is connected.
- When the selected profile is not the one you used last, the new tab becomes the active tab in that profile's window.
- In a cross-origin iframe the cursor does not move. The click still works.
- One task at a time.

## Uninstall

```bash
agy plugin uninstall agy-in-chrome
lsof -ti tcp:4330 | xargs kill   # stop the bridge
```

## License

MIT
