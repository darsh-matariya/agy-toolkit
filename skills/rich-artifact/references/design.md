# Design rules

The person's own words on style, brand or content come first. Then the project's own design system or brand. Then these rules.

A forgettable page has a heading, an intro, bordered tiles and a small chart on a pale ground. A designed page is not longer than a plain one. Its look comes from color, type and one picture, not from more code.

## 0. Design brief (write it first, new for every page)

The look of each page comes from the subject that the user gave you: its facts, its domain, its brand. Nothing comes from an earlier artifact or from an example in this file.

### How to find the brief

Do these steps after you read the source material, and before any code:

1. **List the subject's own material.** Write down, from what you read: what the thing does in one sentence, its main parts (the nouns), what moves between them, its audience, and its brand (logo, colors, README art, site, product screenshots).
2. **VOICE** - who reads it and in what tone, from the user's request ("technical explainer for a developer", "decision memo for a manager", "guide for a new teammate").
3. **IDEA** - one image that shows what THIS subject does. Find it in one of these places, in this order:
   - the subject's own name, brand or art, if it suggests an image
   - the subject's own domain: the real objects that its users work with (a store has shelves and carts, a build tool has a pipeline, a metric has a gauge)
   - a real-world object that does the same job (ask: "what physical thing does what this does?")
   Write two or three candidates, then keep the one that explains the most facts of the subject. If no image fits, use the real system itself, drawn clearly: its parts and what flows between them.
4. **PICTURE** - the main figure of the IDEA with the subject's real parts labeled on it. Say what is drawn and, if useful, what the reader can change.
5. **COLOUR** - ground, ink, one accent. Take them from the brand if it has one, or from the IDEA (the colors that the real object has). Choose a white, deep or real-color ground to fit; do not default to dark.
6. **TYPE** - one display font and one text font with the character of the IDEA or the brand.
7. **LAYOUT** - choose what serves this content, for example:
   - title across the top, the figure full width under it, text in two columns below
   - figure first, finding as the title under it, then the evidence
   - one long horizontal scale or track across the screen, readout above, controls below
   - title and figures on one side, interactive figure on the other
   - a row of panels that share one scale (small multiples)
   - a single centered column, like a well-set memo, for a formal document
   Say how it stacks on a phone.

### The brief comment

Write it as the first lines inside `<style>`:
```
/* VOICE   ...
   IDEA    ...  (and the subject facts that it explains)
   PICTURE ...
   COLOUR  ...
   TYPE    ...
   LAYOUT  ... ; phone: ... */
```

### Examples of the method (do NOT reuse them)

These show how different subjects lead to different briefs. They are not templates. Never copy an IDEA, palette, font or layout from them; derive yours from your subject.

- A caching layer for an API -> IDEA a pantry beside a kitchen: the cook takes what is on the shelf and goes to the market only when the shelf is empty. COLOUR warm wood and white, one tomato red for a miss.
- A quarterly sales report for a shoe brand -> IDEA the brand's own shoe box and its colors; the key figure printed on the box lid; the trend as a shelf of boxes of different heights.
- An onboarding runbook for a Shopify theme repo -> IDEA a store opening checklist on a clipboard; each step a ticked line; Shopify green only for "done".
- A Kubernetes autoscaler -> IDEA a harbor that adds cranes when ships queue; queue length on one axis, crane count on the other.

## 1. The picture

- One main visual, taken from the subject, fills 35-55% of the first screen.
- **Explainer / repo overview:** show the mechanism working beside its controls. Example: buttons for sample inputs ("GET /logo.png", "POST /cart"); clicking one lights up the path through the system and a line of text says what happened and why.
- **Data / report:** the finding is the title, the key figures are large, and the chart that tells the story is the picture, as in a good newspaper.
- **Plan / decision document:** open with the conclusion, what the reader must do, and one graphic that sums it up (a timeline of phases, a before/after, a decision bar). Then tight text under headings that state their point. Keep every fact, decision, owner and caveat.
- **Walkthrough / runbook:** a stepper: numbered steps the reader moves through with Next/Previous, each with its command and a Copy button.
- Draw things so they are recognizable, and label them in place. No legend.
- Never invent data to make a chart look full.

## 1b. Drawing a figure

Draw a figure whenever a shape explains faster than words: a system with parts, a flow, a path, a before/after, a physical metaphor, a timeline. Skip it only for content that has no shape (a short list of facts).

- Inline SVG, drawn by JS at the container's real width (`ResizeObserver`), so it fits a phone and a wide screen. Use the helper in `base.html`.
- Few confident shapes, large enough to read. Draw things recognizably (a train car, a server rack, a file, a gate), with true proportions.
- Choose one light direction: each form gets a base color, a darker shadow side and a light edge; objects cast a flat shadow. Two-stop gradients between neighboring hues for sky, water, glass and metal. Use curves, not only rectangles.
- Label each part in place, next to it, in clear space. No legend. On a phone, shorten the labels (for example "> 350 lines?" when narrow, "more than 350 lines?" when wide).
- **Labels never touch.** Keep at least 4px between two labels, and between a label and a dot or node. Do not place labels with hand-picked offsets and hope: call `fixLabels(fig)` from `base.html` at the end of `draw()`. Mark each label `data-label="1|2|3"` (1 = names, 3 = details), each dot `data-node`, and details that can go `data-optional`.
- **Show fewer labels at once.** Where 3 or more lines meet, or on a phone, show only the label of the selected item. Put the other details (times, notes, prices) in the text panel under the figure.
- **Keep labels short.** A label on a line is 1-3 words ("85 min"). Put the long form ("85 min · Romancecar") in the panel.
- Use the page variables in `fill` and `stroke` (`var(--accent)`), so the figure follows light and dark mode.
- The accent color marks only the thing that matters (the gate, the large load, the result).
- Make it interactive where that helps: a control changes the input and the figure shows the result.
- **Play the process.** When the subject is a process that happens over time (a shot pulled, a request sent, a build, a pipeline, a reaction), give the figure one main button that runs it, with `play()` from `base.html`, over 3-8 seconds. While it runs, the parts move (water flows, the cup fills, a packet travels), and the numbers count up beside it (time, weight, %). At the end, a short line says the result and why. The controls set the inputs before the run.
- **The figure fills its box.** It uses the full width of its card, with no large empty area beside it. On a wide screen, put the parts side by side, not in a narrow column.

## 2. Color

- The subject's own colors lead. Use flat color fields that reach the screen edges: a full-width hero band in a deep tone, then sections on the page ground.
- Three roles: one dominant, one support, one sharp accent. The accent marks only what matters (the result, the active state, the key figure).
- Commit to white, a deep tone, or a real color. Not pale blue-grey. Green only for things that grow or for "success".
- Text is plainly dark on light or light on dark.
- Dark mode is the same idea at night, not an inverted page. Define every color as a CSS variable with `light-dark()`.
- A named mood (retro, pastel, night) fixes one palette for both themes.

## 3. Type

- Use the subject's own lettering if it has one, or any Google Font. Always add a system fallback.
- One display font for titles and one text font (they can be the same family). A mono font only for code.
- Titles 32-56px, line-height 1.05-1.1, one color. Body 16-17px, under 70 characters a line. Nothing smaller than 13px.
- Labels in sentence case.

## 4. Layout

- One balanced first screen with no holes: title, one-line summary, 2-4 key figures, short section links, and the picture beside or below.
- Bands run full width. Content up to 1240px. Columns end together.
- Lower sections are as finished as the first: use the whole width, set key figures large, mark what matters in the accent.
- Most people read it in a narrow pane or on a phone. It must work at 400px and 720px with no sideways scroll.
- A long page gets one row of section links near the top.

## 5. Content

- Cover everything asked, at an expert's depth, each fact once.
- Headings state the point of the section, not the topic.
- Show a comparison or a sequence as simple bars, steps or a diagram in place of prose or a table, not both.
- Code blocks get a Copy button.
- Public statistics carry their source. Check sums, dates and every claim against the source.
- Mark sample content once, in a small line near it.
- Cut your own filler, never the person's content.

## 6. Interaction

- Interaction serves understanding: choose an input and see the result, run the process with a Play button, switch a tab, step through a process, filter a list, expand a detail. No decoration.
- The page opens in a working state (one option already selected), so the first view is never empty.
- Controls: styled, at least 44px targets, visible focus ring, keyboard usable.
- Everything to read is present at load. Nothing waits for a scroll to appear.
- Any motion is off under `prefers-reduced-motion`. Never animate filtered or blended elements.

## 7. Diagrams

- Prefer hand-built HTML/CSS boxes and arrows or inline SVG, styled with the page's own variables, so diagrams match the theme and can be interactive.
- An SVG chart is drawn at its real width (`ResizeObserver`), each label in clear space.
- Bars and timelines are HTML rows with a `%` width.
- Mermaid is allowed for a large static graph only: load it pinned from cdnjs and give it the page's colors with `themeVariables`.

## 8. Code rules

- Write little code: flat CSS on element selectors and short class names. Repeated items and data go in JS arrays rendered with `map().join('')`.
- `*{box-sizing:border-box;min-width:0}`; grid tracks `minmax(0,1fr)`; `overflow-x:clip` on body.
- Every table, `pre` and wide diagram sits in an `overflow-x:auto` wrapper. Wide tables use the `.stack` class from `base.html` on phones.
- One script error blanks every graphic: put the script last, wrap it in `{ }`, declare before use.
- Values from files or users are text: use `textContent`, or escape `& < > " '`.
- Libraries: UMD builds pinned to an exact version, loaded before the script that uses them.

## 9. Common breakages (check each one)

- **Overlapping links or buttons.** `*{min-width:0}` lets flex items shrink under their text, so the text overlaps. Every row of links, tabs or chips uses `display:flex; flex-wrap:wrap; gap:...` and its items get `flex:none`. Never `white-space:nowrap` on a row that cannot scroll.
- **Key figures that wrap.** A key figure is 6 characters or fewer ("0.6.0", "16.2+", "12"). Put a range or a word in the small label under it, not in the figure.
- **Long button labels.** Chip and button labels are 1-4 words. No "1." numbering in labels.
- **ALL-CAPS text.** No `text-transform:uppercase` and no uppercase eyebrows or section labels. Sentence case only.
- **A figure in a corner of its box.** The figure fills a third of its card and the rest is empty. Cause: the code measured `fig.clientWidth` (the svg's own size). Measure `fig.parentElement.clientWidth` and keep `#fig{width:100%}`.
- **A label background left behind.** A pill or box stays where the label was, because `fixLabels` moved only the text. Put the text and its background in one `<g data-label>`.
- **Labels that touch in a figure.** Two SVG labels, or a label and a dot, closer than 4px. Cause: fixed offsets chosen by eye. Use `fixLabels(fig)`, and make sure that the console shows no "label overlap".
- **Faded parts that cannot be read.** Inactive nodes keep at least 0.4 opacity and their labels stay readable.
- **Text too wide.** Body text stays under 70 characters a line, also inside wide cards.

## 10. Design cards

Use a card ONLY when the subject has no brand and your brief found no IDEA with its own colors. Pick the card that fits the content best, and never the card that the previous artifact used. A subject with its own brand or IDEA ignores the cards.

- **Lab poster.** Type: Red Hat Display 700 + Red Hat Text. Color: oxford blue `#0b1f4b` band, white panels, magenta `#e0115f` for the result; night `#070f26`. Layout: small multiples in a row on one scale, title band above.
- **Audit report.** Type: Manrope 700 + Manrope. Color: white, ink `#101418`, one slab of warm yellow `#ffd84a` behind the key figure only, slate; night `#101418`. Layout: figure first: chart at the top, finding under it, table after.
- **Precision instrument.** Type: Geist 500 + Geist. Color: aluminium `#e9eaec`, black, orange `#ff4f00` pointer; night `#141517`. Layout: one long horizontal scale across the screen, readout above, controls below.

## 11. Leave out

Restated numbers, filler intros ("In this document we will..."), a theme switch button, tracked capitals or monospace eyebrows, "01/02/03" numbering, a colored word in the headline, accent bars on cards, cream with a serif and rust, navy or black with amber or neon, purple gradients, Bricolage Grotesque, emoji icons, slogans, a legend for a diagram that can be labeled in place.
