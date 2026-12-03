---
name: sda-setup
description: "Sets up or updates the SDA tool in the current project. Use when the user's intent is to install, initialise, configure, or update SDA — even if they don't use those exact words. Triggers include: asking to set up, update, install or reconfigure SDA."
---

# SDA Project Setup

Scaffold the `.sda/` folder in a project so the SDA agents can work.

---

## Workflow

Resolve `<skill>` to the directory containing this `SKILL.md`.

1. Post `SDA Setup` verbatim.
2. Run the setup script.
3. Run the write-config script.
4. Post `Done` verbatim.

**Windows** — a path without spaces runs directly; a path with spaces needs `& "<path>"`:

```
<skill>\assets\scripts\powershell\setup.ps1
<skill>\assets\scripts\powershell\write-config.ps1 -TemplateFile ".sda/resources/project-config.example.json" -ConfigFile ".sda/project-config.json"
```

**macOS / Linux:**

```
bash "<skill>/assets/scripts/bash/setup.sh"
bash "<skill>/assets/scripts/bash/write-config.sh" ".sda/resources/project-config.example.json" ".sda/project-config.json"
```

Do not assign paths to variables. Do not use `&` unless the path has spaces.
