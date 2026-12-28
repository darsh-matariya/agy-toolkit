# agy-in-chrome

A skill of [agy-toolkit](../../README.md). The agent works **visibly in your own Chrome**, like Claude in Chrome. It uses your logins and your profiles. It does not need an extension.

> Antigravity already has the **chrome-devtools** skill, which controls Chrome through `chrome-devtools-mcp`. This skill uses the same tool. It only makes the work **visible**, like Claude in Chrome: you see the agent's tab, the border, the label and each click.

![The agent at work in a Chrome tab: blue border, label "Antigravity is working here" with a Stop button, and the blue cursor](../../docs/screenshot.png)

## What you see

- The agent opens **a new tab**. It does not change your tabs.
- The tab has a **blue border** and the label **"Antigravity is working here"**, with the current step and a **Stop** button.
- A **blue cursor** moves to each element and shows a ripple before each click.
- When the task is complete, the tab closes. When the task fails, the tab stays open with a red label, so you can see the problem.

## Chrome profiles

The agent opens its tab in the Chrome profile that fits the task. If it cannot choose one, it shows a **Connect** and an **Ignore** button in each profile. Click **Connect** in the profile that you want.

## Requirements

- macOS (the skill reads Chrome files at `~/Library/Application Support/Google/Chrome`)
- Google Chrome 144 or later
- `node` (for `npx`), `jq`, `python3`, `curl`, `perl`
- The Antigravity terminal sandbox must be off. The sandbox blocks the Chrome files and the local bridge, and you get `PermissionError: Operation not permitted`.

## Quick setup

Do these steps one time, in this sequence.

1. Install the tools. macOS already has `python3`, `curl` and `perl`.

   ```bash
   brew install node jq
   ```

2. Install the toolkit:

   ```bash
   agy plugin install https://github.com/darsh-matariya/agy-toolkit
   ```

3. Turn on remote debugging in Chrome. The skill cannot connect to Chrome without it. Run this command, then **turn on remote debugging** on the page that opens:

   ```bash
   open -a "Google Chrome" "chrome://inspect/#remote-debugging"
   ```

4. Turn off the Antigravity terminal sandbox. The sandbox blocks the Chrome files, and you get `Operation not permitted`.

   - **agy CLI** (in any terminal, for example cmux): run this command in a normal terminal, not inside agy. It adds `"agentMode": ""` and `"enableTerminalSandbox": false` to `~/.gemini/antigravity-cli/settings.json`, and keeps the other keys in the file.

     ```bash
     f=~/.gemini/antigravity-cli/settings.json; mkdir -p ~/.gemini/antigravity-cli; [ -f "$f" ] || echo '{}' > "$f"; tmp=$(mktemp) && jq '. + {agentMode:"", enableTerminalSandbox:false}' "$f" > "$tmp" && mv "$tmp" "$f"
     ```

     Then start `agy` again. Do not use `--sandbox` or `--mode=auto`. You can also type `/config` in agy and set **Sandbox Mode** to off.

   - **Antigravity app:** go to **Settings > Permissions > Permission Preset**, and select **Turbo**.

5. Do a test task:

   ```text
   /agy-toolkit:agy-in-chrome Go to gmail and open the third mail
   ```

   Chrome asks **"Allow remote debugging?"**. Click **Allow**. Chrome asks only when the local bridge starts. The bridge then stays on, so you do not get the prompt again for each action.

> [!WARNING]
> Step 4 turns off the sandbox for all tasks, not only for this skill. After this, agent commands can use all your files.

## Use

Ask in chat, or use the slash command:

```text
In my Chrome, open <site> and <do the task>
/agy-toolkit:agy-in-chrome <your task>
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
    ├── profiles.py     finds the Chrome profile to use
    ├── overlay.js      border, label, Stop button, cursor and ripple (Shadow DOM, pointer-events: none)
    └── chooser.js      the Connect / Ignore tab
```

- The agent reads pages as accessibility snapshots saved to a file, and greps only the lines that it needs. This uses fewer tokens than screenshots.
- The visible layer is added again after each page load. Page snapshots do not include it.

## Limits

- Chrome shows the bar "Chrome is being controlled by automated test software" while the bridge is connected.
- Sometimes the new tab becomes the active tab in its Chrome window.
- In a cross-origin iframe the cursor does not move. The click still works.
- One task at a time.

## Stop the bridge

```bash
lsof -ti tcp:4330 | xargs kill
```
