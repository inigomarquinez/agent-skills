# AGENTS.md

Instructions for AI agents working on this repository. Read them before changing
anything: this repo ships instructions that other agents will follow.

## What this repository is

A collection of portable [Agent Skills](https://agentskills.io/specification). Each
skill is a folder under `skills/` with a `SKILL.md` file and, optionally, `scripts/`,
`references/` and `assets/`. Consumers install skills with the `skills` CLI or by
copying a folder into `~/.agents/skills/`.

## Hard rules

1. **One skill per directory.** `skills/<skill-id>/SKILL.md`. `<skill-id>` must be
   lowercase kebab-case (`^[a-z0-9]+(-[a-z0-9]+)*$`) and must match `name` in the
   frontmatter exactly.
2. **The description is the trigger.** It must say what the skill does and when to use
   it, with the keywords a user would actually type. Maximum 1024 characters.
3. **Stay client-agnostic.** No vendor-specific frontmatter (`disable-model-invocation`,
   `opencode/*`) and no absolute client paths. Portable fields only: `name`,
   `description`, `license`, `compatibility`, `metadata`, and `allowed-tools` if a tool
   must be pre-approved. Put author and version under `metadata`.
4. **Keep `SKILL.md` small.** Under 500 lines and roughly 5k tokens. Move detail to
   `references/` and state the exact condition to read each file.
5. **Prefer the upstream CLI.** A skill should wrap an official or documented CLI, not
   reimplement an API client. If a script is unavoidable, use POSIX `sh` or `python3`
   standard library only, with no undeclared dependencies. Read-only by default, no
   destructive commands, helpful error messages. Declare runtime requirements
   (binaries, scopes, network access) in `compatibility`.
6. **Nothing sensitive.** No secrets, tokens, internal hostnames, customer names,
   personal data or employer-specific knowledge. Examples use `example.com` and
   fictional values. Assume every commit is public forever. Skills that need
   credentials read them from the environment and say so in `compatibility`.
7. **Pin everything.** GitHub Actions use the full commit SHA with the version in a
   comment (`uses: owner/action@<40-hex-sha> # vX.Y.Z`), never a mutable tag. npm and
   Python tooling uses an exact version. Prefix every workflow step `name` with a single
   emoji so the run view stays scannable.
8. **English only** for code, docs and commit messages.

## Before opening a pull request

```bash
# 1. Validate every skill against the specification
skills-ref validate ./skills/<skill-id>

# 2. Lint Markdown and shell scripts
npx markdownlint-cli2
shellcheck skills/*/scripts/*.sh

# 3. If the skill has scripts, run it once against a real task
```

Also update the skills table in `README.md` when adding or removing a skill, and keep
`SECURITY.md` in sync if a skill gains new capabilities (network access, file writes,
automation permissions).

## Out of scope

- Do not edit `LICENSE`.
- Do not reformat unrelated files or run repository-wide formatters.
- Do not add CI steps that require secrets or paid actions.
