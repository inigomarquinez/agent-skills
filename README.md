# agent-skills

[![License: MIT](https://img.shields.io/github/license/inigomarquinez/agent-skills?style=flat-square&labelColor=292a44&color=663399)](./LICENSE)
[![validate](https://github.com/inigomarquinez/agent-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/inigomarquinez/agent-skills/actions/workflows/validate.yml)

> [!NOTE]
> Portable [Agent Skills](https://agentskills.io): reusable instructions, scripts and
> reference material that AI coding agents load only when a task needs them.

A skill is a folder with a `SKILL.md` file. The agent sees its `name` and `description`
at startup, and loads the full instructions only when the task matches. That keeps the
context small while making specialised knowledge available on demand.

This repository follows the open [Agent Skills specification](https://agentskills.io/specification)
and stays client-agnostic: no vendor-specific fields, no client paths inside the skills.

## Skills

| Skill                          | What it does                                                                                       | Requirements            |
| ------------------------------ | -------------------------------------------------------------------------------------------------- | ----------------------- |
| [`calendar-event`](./skills/calendar-event/SKILL.md) | Creates an event in the user's calendar with title, start/end, calendar, location, alarm and agenda. | macOS, Calendar.app     |
| [`git-release`](./skills/git-release/SKILL.md)       | Summarises changes since the last tag, proposes a semantic version and drafts the release notes.      | git, POSIX shell        |

## Install

### With the skills CLI

```bash
# Global: available in every project
npx skills add inigomarquinez/agent-skills -g

# Project: installed into .agents/skills and recorded in skills-lock.json
npx skills add inigomarquinez/agent-skills

# Only one skill
npx skills add inigomarquinez/agent-skills --skill git-release -g
```

### Manually

Copy the skill folder into any directory your agent scans:

| Scope                       | Path                        |
| --------------------------- | --------------------------- |
| Cross-client (recommended)  | `~/.agents/skills/<id>/`    |
| Project cross-client        | `.agents/skills/<id>/`      |
| Claude Code                 | `~/.claude/skills/<id>/`    |
| OpenCode                    | `~/.config/opencode/skills/<id>/` |

## Use

Mention the skill by name, or just describe the task:

```text
@git-release prepare v2.0.0 from the commits since v1.9.3
```

```text
Create a calendar event for the architecture review on Tuesday at 10:00,
one hour, agenda: API boundaries, migration plan.
```

## Writing a skill

```text
skills/<skill-id>/
├── SKILL.md          # required: frontmatter + instructions
├── scripts/          # optional: executable code
├── references/       # optional: material loaded on demand
└── assets/           # optional: templates, images, data
```

Rules of thumb:

- `<skill-id>` is lowercase kebab-case and must match `name` in the frontmatter.
- `description` says **what** the skill does and **when** to use it; it is the only
  thing the model sees before activating the skill.
- Keep `SKILL.md` under 500 lines. Move details to `references/` and tell the agent
  exactly when to read each file.
- Scripts must be read-only by default, idempotent when possible, and must not depend
  on network access unless the skill documents it.

Validate against the reference implementation:

```bash
pip install "git+https://github.com/agentskills/agentskills.git@83021e2#subdirectory=skills-ref"
skills-ref validate ./skills/git-release
```

## Repository layout

```text
.
├── .github/
│   ├── CODEOWNERS
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/validate.yml   # spec validation, lint, secret scan
├── AGENTS.md                    # instructions for agents working on this repo
├── SECURITY.md                  # how to report a vulnerable skill
└── skills/
    ├── calendar-event/
    └── git-release/
```

## Security

Skills are executable content: the instructions steer an agent and anything under
`scripts/` runs on your machine. Review a skill before installing it and pin it to a
tag or commit if you need reproducibility. To report a problem, follow
[SECURITY.md](./SECURITY.md) — never open a public issue.

## License

Distributed under the MIT License. See [LICENSE](./LICENSE) for more information.
