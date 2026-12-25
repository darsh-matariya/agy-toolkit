# Page types

Each type lists what the first screen must SAY, and the sections in order. Use only the sections that the content needs.
The look, the layout and the picture come from the design brief (`design.md` section 0), not from this file. The pictures below are examples of what the figure can show; draw it in the style of your IDEA.

## Explainer ("explain how X works")

- **First screen:** the name of the thing, one line on what it does, 2-4 key facts, and the main figure.
- **Picture:** a drawn figure of the IDEA with the real parts labeled. Where it helps, make it interactive: 3-5 sample inputs, and a click shows the path that input takes and one sentence on what happened. Open with one input selected.
- **Sections:** how it works in 3 steps -> the key concepts, each with a one-line definition -> what is different from the usual way (a two-column comparison) -> limits and edge cases.

## Repo or architecture overview

- **First screen:** repo name, one line on what it is for, the status caveat if any (pre-1.0, deprecated), key figures (version, supported range, number of packages/commands), section links, and the main figure (request path, data flow or build pipeline, drawn in the style of the IDEA).
- **Sections:** the pipeline as 3 step columns -> day-to-day commands (what you run / instead of / what you get) -> how it differs from the usual tool -> extra features as a card grid -> packages/modules in two groups (what users install vs internals) -> file or language breakdown as bars -> quality checks and what is not supported.
- **Sources:** README, package manifests, docs folder, `git log -1`. Put the commit and date in the footer.

## Implementation plan

- **First screen:** "Plan: <specific change>", status, the outcome in one line, and a phase timeline (HTML rows with `%` widths, or a step strip) as the picture.
- **Interaction:** tabs or a stepper per phase, or a file list where a click shows the change and the reason.
- **Sections:** goal and success criteria -> architecture before/after -> files to change (file | change | reason) -> steps as a checklist -> risks beside the step they affect -> verification plan -> open questions -> changelog.

## Report / audit

- **First screen:** the finding as the title ("LCP is 4.1s on PDP, 1.6s over budget"), the key figures large, and the chart that proves the finding.
- **Interaction:** switch page/device/metric, or hover a bar for its value.
- **Sections:** findings ranked by impact -> evidence for each (chart or table) -> causes -> recommendations with owner and effort -> method and data source.

## Comparison / decision

- **First screen:** the recommendation in one line, and a bar or score view of the options on the criteria that decide it.
- **Interaction:** toggles for the criteria weights, or a selector that highlights one option across all criteria.
- **Sections:** the decision and why -> options side by side -> trade-offs -> risks of the chosen option -> what would change the decision.

## Walkthrough / runbook

- **First screen:** what the procedure does, how long it takes, what you need before you start, and the stepper.
- **Picture (interactive):** numbered steps with Next/Previous and arrow keys. Each step shows the command with a Copy button and the expected result.
- **Sections:** prerequisites -> the steps -> how to verify -> how to roll back -> troubleshooting as expandable items.
