---
name: rich-artifact
description: Makes every artifact one designed, interactive, single-file HTML page (custom fonts, a real color theme, light and dark mode, JavaScript interaction, diagrams) saved locally. Never a Markdown file. Use this skill whenever you write or update any artifact or document - implementation plans, walkthroughs, task summaries, explainers, "explain how X works" answers, repo or architecture overviews, audits, reviews, reports, comparisons, decisions and runbooks.
user-invocable: true
argument-hint: "subject of the artifact"
---

# Rich Artifact

Every artifact is a page that a good design studio could have made. It is judged in its first second.
A plain Markdown file with black text on white is a failure. A Markdown file cannot have fonts, colors or JavaScript, so the real artifact is an HTML page.

## Output (one file only)

Save ONE file in the artifact directory of this conversation (`<appDataDir>/brain/<conversation-id>/`):

- **`<slug>.html`** - the whole artifact. One self-contained file: inline CSS, inline JS, inline SVG. Start from `assets/base.html`.

Then keep a copy in the workspace, if this conversation has an active workspace:

- Copy the file to **`<workspace>/artifacts/<slug>.html`**. Make the `artifacts/` folder if it does not exist.
- If the workspace is a git repo, make sure that its root `.gitignore` has the line `artifacts/`. Add the line if it is missing. Make the `.gitignore` file if it does not exist. Do not change other lines.
- If there is no workspace, do not make a copy.

Rules:
- Do NOT create a `.md` file, a companion file, a summary file or any other file (the only exception is the workspace copy above). Everything (TL;DR, key facts, diagrams, tables, sources) goes inside the HTML page.
- The page is local only. Do NOT deploy, publish or upload it, and do NOT create a public URL.
- The page can load only Google Fonts and pinned libraries from `cdnjs.cloudflare.com` or `cdn.jsdelivr.net`. Give each font a system fallback, so the page still reads well offline.
- No build step, no framework, no npm install.
- When you update an artifact, edit the same HTML file. Do not make a second copy. Then copy it again to `<workspace>/artifacts/<slug>.html`, so that the two files stay the same.

## Workflow

1. **Read** `references/design.md` (the visual rules) and `references/page-types.md` (what goes on each kind of page). Do this before you write any HTML. Every time.
2. **Classify** the artifact: explainer, plan, report, comparison/decision, walkthrough/runbook, or repo overview.
3. **Get the facts first.** Read the code, README, data or logs. Every number, version, name and claim on the page must come from a source that you read. Never invent numbers.
4. **Write the design brief.** Before any HTML, write this comment as the first lines inside `<style>`. Each page gets a NEW brief, made from THIS subject (see "Design brief" in `design.md`):
   ```
   /* VOICE   who reads it and in what tone
      IDEA    one image or metaphor taken from the subject
      PICTURE the main figure that shows the IDEA (what is drawn, what moves)
      COLOUR  ground, ink, one accent, from the subject
      TYPE    display font + text font
      LAYOUT  how the first screen is arranged, and on a phone */
   ```
5. **Do not repeat yourself.** Do not reuse the colors, fonts, layout or picture of an earlier artifact, and do not copy a layout from an example. A dark hero with an interactive card on the right is ONE possible layout, not the default. Two artifacts on different subjects must look clearly different.
6. **Write** `<slug>.html`. Use `assets/base.html` only as the technical skeleton (theme variables, resets, phone tables, copy buttons). It has no layout: build the layout from your brief. Draw the figure when the content needs one (see "Drawing a figure" in `design.md`).
7. **Check** - open the page and fix once:
   - `open "<path>/<slug>.html"` (macOS) to show it to the user.
   - If you have a browser or screenshot tool, look at it at 1280px and at 400px wide, in light and in dark mode. Click each control once. Check the browser console for errors and for "label overlap" warnings. Select each item of the figure once and look again, because the labels change.
   - Run the Quality check below. Fix what fails. Do not loop more than once.
8. **Copy** the file to `<workspace>/artifacts/<slug>.html` and check `.gitignore` (see "Output").
9. **Reply** with one sentence on what the page shows, and the `file://` path of the HTML page. If you made a workspace copy, also give its path.

## Quality check

- [ ] The design brief comment exists, and its IDEA comes from this subject
- [ ] The page does not look like the previous artifact (different colors, type, layout and picture)
- [ ] A figure is drawn where the content needs one, labeled in place, and `fixLabels(fig)` runs at the end of its `draw()`
- [ ] The first screen gives the conclusion: specific title, one-line summary, 2-4 key figures, and the main picture
- [ ] The page has a real color theme (not black text on plain white), one display font and one text font, and it reads well in light AND dark mode
- [ ] The main picture is interactive where the page type requires it, and every control works
- [ ] A process that happens over time has a Play button that runs it with `play()`, with moving parts and numbers that count up
- [ ] The figure fills the width of its box, with no large empty area beside it
- [ ] Each section heading states a point ("An app installs two packages"), not a topic ("Packages")
- [ ] Comparisons and sequences are shown as bars, steps or diagrams, not as long prose
- [ ] No sideways scroll at 400px; every table, code block and wide diagram scrolls in its own box
- [ ] Every fact comes from a source you read; caveats sit beside the facts they qualify
- [ ] No filler, no repeated numbers, nothing from the "Leave out" list in `design.md` (no ALL-CAPS eyebrows or labels)
- [ ] Nothing from "Common breakages" in `design.md`: no overlapping links or labels, no key figure that wraps to two lines
- [ ] No console errors; script is last and wrapped in `{ }`
- [ ] Only one file exists: `<slug>.html`. No `.md` file, no deploy, no public URL

## Files

- `references/design.md` - visual rules: picture, color, type, layout, interaction, diagrams, code rules, design cards, leave-out list.
- `references/page-types.md` - the first screen, the main picture and the sections for each artifact type.
- `assets/base.html` - technical skeleton only: theme variables, light/dark, resets, phone tables, copy buttons, an SVG drawing helper. No layout.
