# rich-artifact

A skill of [agy-toolkit](../../README.md). The agent makes each artifact **one designed, interactive HTML page**, in the style of Claude artifacts.

You give a subject. The agent researches it, writes a design brief from the subject, and makes **one self-contained HTML file** with:

- a color theme, a display font and a text font that come from the subject
- one main picture or figure, drawn in SVG, with labels that do not touch
- controls that work, and a Play button for processes that occur over time
- a layout that works at 400px wide and on a wide screen, in light and dark mode

The skill makes no `.md` file. It does not deploy the page and it makes no public URL.

## Requirements

None. This skill does not need Chrome remote debugging.

## Use

Ask in chat, or use the slash command:

```text
Make an artifact: <your subject>
/agy-toolkit:rich-artifact <your subject>
```

Examples:

```text
Make an artifact: a 7-day Japan itinerary for Tokyo, Hakone, Kyoto, Nara and Osaka.
Make an artifact: how an espresso shot works, from grind size to extraction time to taste.
```

The agent replies with the `file://` path of the HTML page. Open it in a browser.

## Saved copy in your project

The agent also saves a copy of each artifact in the `artifacts/` folder of your open workspace:

```text
<workspace>/artifacts/<slug>.html
```

- If the workspace is a git repo, the agent adds `artifacts/` to its `.gitignore`. Git does not commit or push the copies.
- When the agent changes an artifact, it updates the copy too.
- If no workspace is open, the agent does not make a copy.

To share an artifact, send its `.html` file (for example in Slack or email). The person opens it in a browser.

## How it works

```text
skills/rich-artifact/
├── SKILL.md                 the workflow: classify, research, write the design brief, build, check, reply
├── references/
│   ├── design.md            design rules: the brief, the picture, figures, color, type, layout, interaction
│   └── page-types.md        what each page type must show: explainer, repo overview, plan, report, comparison
└── assets/
    └── base.html            the skeleton: theme variables, copy buttons, and the figure helpers draw(), fixLabels(), play()
```
