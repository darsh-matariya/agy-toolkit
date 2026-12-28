# agy-toolkit

An [Antigravity](https://antigravity.google) plugin with skills that make the agent more visible and its output easier to read. You install one plugin and you get all the skills.

## Skills

| Skill | What it does | Details |
|---|---|---|
| agy-in-chrome | The agent works **visibly in your own Chrome**, like Claude in Chrome. It uses your logins and your profiles. | [README](skills/agy-in-chrome/README.md) |
| rich-artifact | The agent makes each artifact **one designed, interactive HTML page**, in the style of Claude artifacts. | [README](skills/rich-artifact/README.md) |

Each skill README gives its requirements, its use, and how it works.

## Install

Run this command:

```bash
agy plugin install https://github.com/darsh-matariya/agy-toolkit
```

**Manual install (no CLI):**

```bash
git clone https://github.com/darsh-matariya/agy-toolkit ~/.gemini/config/plugins/agy-toolkit
```

The plugin then shows in Antigravity (**Plugins > Installed**). Some skills need more setup. Refer to the README of each skill.

## Update

```bash
cd ~/.gemini/config/plugins/agy-toolkit && git pull
```

## Uninstall

```bash
agy plugin uninstall agy-toolkit
```

## License

MIT
