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
Both skills are thin wrappers around Google's official
[Workspace CLI](https://developers.google.com/workspace/guides/workspace-cli) (`gwscli`).

## Skills

| Skill                                                | What it does                                                                                                        | Requirements                    |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------- |
| [`calendar-event`](./skills/calendar-event/SKILL.md) | Creates an event in Google Calendar with title, start and end, calendar, location, agenda, attendees, recurrence and Meet. | `gwscli` + OAuth client         |
| [`gmail-draft`](./skills/gmail-draft/SKILL.md)       | Creates a draft in Gmail with recipients, subject, body, HTML and attachments, without sending it.                    | `gwscli` + OAuth client         |

## Install

### With the skills CLI

```bash
# Global: available in every project
npx skills add inigomarquinez/agent-skills -g

# Project: installed into .agents/skills and recorded in skills-lock.json
npx skills add inigomarquinez/agent-skills

# Only one skill
npx skills add inigomarquinez/agent-skills --skill gmail-draft -g
```

### Manually

Copy the skill folder into any directory your agent scans:

| Scope                      | Path                              |
| -------------------------- | --------------------------------- |
| Cross-client (recommended) | `~/.agents/skills/<id>/`          |
| Project cross-client       | `.agents/skills/<id>/`            |
| Claude Code                | `~/.claude/skills/<id>/`          |
| OpenCode                   | `~/.config/opencode/skills/<id>/` |

## Requirements

Both skills run on the official
[Google Workspace CLI](https://developers.google.com/workspace/guides/workspace-cli)
(`gwscli`):

1. Install `gwscli` following Google's instructions for your platform.
2. Register your own OAuth client:
   `gwscli auth setup --oauth_client_file=~/Downloads/client_secret.json`.
3. Authorize each command once, in your terminal:

   ```bash
   gwscli auth login calendar create_event
   gwscli auth login gmail create_draft
   ```

4. Check the result with `gwscli auth status`.

Authorization is incremental: each command receives only the scopes it needs
(`calendar` and `gmail.compose`). The skills never run the interactive login
themselves; they hand it back to you.

## Use

Mention the skill by name, or just describe the task:

```text
@calendar-event book the architecture review on Wednesday 10:00-11:00 in the Work
calendar, agenda: API boundaries, migration plan.
```

```text
@gmail-draft draft an email to ana@example.com summarising the migration plan and
copying the team.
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
- **Prefer an official or upstream CLI over a custom script.** A skill should be a thin,
  documented wrapper, not a reimplementation of an API client.
- If a script is unavoidable, use the Python standard library or POSIX shell, keep it
  read-only by default, expose `--help`, and never reach the network unless the skill
  documents it.

Validate against the reference implementation:

```bash
pip install "git+https://github.com/agentskills/agentskills.git@83021e2#subdirectory=skills-ref"
skills-ref validate ./skills/gmail-draft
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
    │   └── SKILL.md
    └── gmail-draft/
        └── SKILL.md
```

## Security

Skills are executable content: the instructions steer an agent and anything under
`scripts/` runs with your permissions. Review a skill before installing it and pin it to
a tag or commit if you need reproducibility. To report a problem, follow
[SECURITY.md](./SECURITY.md) — never open a public issue.

## License

Distributed under the MIT License. See [LICENSE](./LICENSE) for more information.

## Useful links

- [Google Workspace CLI](https://developers.google.com/workspace/guides/workspace-cli):
  Google's official CLI, used by both skills in this repository.
- [Agent Skills](https://agentskills.io/): what skills are and how agents load them.
- [Specification](https://agentskills.io/specification): frontmatter fields, directory
  layout, progressive disclosure and validation rules.
- [Best practices](https://agentskills.io/skill-creation/best-practices): how to scope a
  skill and spend context wisely.
- [agentskills/agentskills](https://github.com/agentskills/agentskills): reference
  implementation and the `skills-ref` validator.
- [AGENTS.md](https://agents.md/): open format for repository-level agent instructions.
- [skills CLI](https://github.com/vercel-labs/skills): install, update and pin skills
  across agents.
- [skills.sh](https://skills.sh/): directory of published skills, with packs and audits.
- [googleworkspace/cli](https://github.com/googleworkspace/cli): the community `gws`
  project that preceded the official CLI.
- [anthropics/skills](https://github.com/anthropics/skills): reference skills and the
  original specification repository.
