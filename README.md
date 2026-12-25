# agy-toolkit

An [Antigravity](https://antigravity.google) plugin with two skills:

| Skill | What it does |
|---|---|
| [agy-in-chrome](#agy-in-chrome) | The agent works **visibly in your own Chrome**, like Claude in Chrome. It uses your logins and your profiles. |
| [rich-artifact](#rich-artifact) | The agent makes each artifact **one designed, interactive HTML page**, in the style of Claude artifacts. |

## Install

Run this command. It installs the plugin and opens the Chrome page for remote debugging:

```bash
agy plugin install https://github.com/darsh-matariya/agy-toolkit && open -a "Google Chrome" "chrome://inspect/#remote-debugging"
```

On the page that opens, **turn on remote debugging**. The agy-in-chrome skill cannot connect to Chrome without it. The rich-artifact skill does not need this step.

**Manual install (no CLI):**

```bash
git clone https://github.com/darsh-matariya/agy-toolkit ~/.gemini/config/plugins/agy-toolkit && open -a "Google Chrome" "chrome://inspect/#remote-debugging"
```

The plugin then shows in Antigravity (**Plugins > Installed**).

> rich-artifact is also available as a separate plugin: [darsh-matariya/rich-artifact](https://github.com/darsh-matariya/rich-artifact). Install only one of the two plugins. If you install the two plugins, the agent sees the rich-artifact skill two times.

## Update

```bash
cd ~/.gemini/config/plugins/agy-toolkit && git pull
```

## Uninstall

```bash
agy plugin uninstall agy-toolkit
lsof -ti tcp:4330 | xargs kill   # stop the Chrome bridge
```

---

## agy-in-chrome

> Antigravity already has the **chrome-devtools** skill, which controls Chrome through `chrome-devtools-mcp`. This skill uses the same tool. It only makes the work **visible**, like Claude in Chrome: you see the agent's tab, the border, the label and each click.

![The agent at work in a Chrome tab: blue border, label "Antigravity is working here" with a Stop button, and the blue cursor](docs/screenshot.png)

### What you see

- The agent opens **a new tab**. It does not change your tabs.
- The tab has a **blue border** and the label **"Antigravity is working here"**, with the current step and a **Stop** button.
- A **blue cursor** moves to each element and shows a ripple before each click.
- When the task is complete, the tab closes. When the task fails, the tab stays open with a red label, so you can see the problem.

### Chrome profiles

The agent opens its tab in the Chrome profile that fits the task. If it cannot choose one, it shows a **Connect** and an **Ignore** button in each profile. Click **Connect** in the profile that you want.

### Requirements

- macOS (the skill reads Chrome files at `~/Library/Application Support/Google/Chrome`)
- Google Chrome 144 or later
- `node` (for `npx`), `jq`, `python3`, `curl`, `perl`

### First task

When you start the first task, Chrome asks **"Allow remote debugging?"**. Click **Allow**. Chrome asks only when the local bridge starts. The bridge then stays on, so you do not get the prompt again for each action.

### Use

Ask in chat, or use the slash command:

```text
In my Chrome, open <site> and <do the task>
/agy-in-chrome <your task>
```

### Safety rules in the skill

- The agent asks you in chat before it buys, pays, sends, posts, publishes, deletes, or changes settings.
- When you click **Stop**, the agent does not do the next action.
- The agent does not solve CAPTCHAs or "verify you are human" checks. It stops and tells you.
- The agent works only in its own tab.

### How it works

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

### Limits

- Chrome shows the bar "Chrome is being controlled by automated test software" while the bridge is connected.
- Sometimes the new tab becomes the active tab in its Chrome window.
- In a cross-origin iframe the cursor does not move. The click still works.
- One task at a time.

---

## rich-artifact

You give a subject. The agent researches it, writes a design brief from the subject, and makes **one self-contained HTML file** with:

- a color theme, a display font and a text font that come from the subject
- one main picture or figure, drawn in SVG, with labels that do not touch
- controls that work, and a Play button for processes that occur over time
- a layout that works at 400px wide and on a wide screen, in light and dark mode

The skill makes no `.md` file. It does not deploy the page and it makes no public URL.

### Use

Ask in chat, or use the slash command:

```text
Make an artifact: <your subject>
/rich-artifact <your subject>
```

Examples:

```text
Make an artifact: a 7-day Japan itinerary for Tokyo, Hakone, Kyoto, Nara and Osaka.
Make an artifact: how an espresso shot works, from grind size to extraction time to taste.
```

The agent replies with the `file://` path of the HTML page. Open it in a browser.

### How it works

```text
skills/rich-artifact/
├── SKILL.md                 the workflow: classify, research, write the design brief, build, check, reply
├── references/
│   ├── design.md            design rules: the brief, the picture, figures, color, type, layout, interaction
│   └── page-types.md        what each page type must show: explainer, repo overview, plan, report, comparison
└── assets/
    └── base.html            the skeleton: theme variables, copy buttons, and the figure helpers draw(), fixLabels(), play()
```

## License

MIT
