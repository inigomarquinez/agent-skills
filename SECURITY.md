# Security policy

## Scope

Agent Skills are executable content. The `SKILL.md` instructions steer an agent that
can read and write files, and anything under `scripts/` runs on the user's machine with
their permissions. Treat a skill like code you install, not like documentation you read.

In scope:

- Instructions that could cause data exfiltration, destructive actions or privilege
  escalation when followed by an agent.
- Vulnerabilities in the scripts shipped with a skill.
- Prompt injection or hidden instructions aimed at the agent rather than the user.

## Reporting a vulnerability

**Do not open a public issue.** Use GitHub's private vulnerability reporting:

<https://github.com/inigomarquinez/agent-skills/security/advisories/new>

Please include:

- The affected skill (and commit or tag).
- Impact: what an agent could do wrong while following it.
- Reproduction: the prompt and command that trigger the behaviour.
- Suggested fix, if you have one.

## Response

This is a personal project maintained on a best-effort basis. Expect an
acknowledgement within 7 days. Fixes land on `main` and consumers are told to update
their pinned copy; if the issue is exploitable, a GitHub Security Advisory is published
so that dependency scanners can flag it.

## For consumers

- Read `SKILL.md` and every file under `scripts/` before installing a third-party skill.
- Pin what you install: `npx skills add inigomarquinez/agent-skills@v1.0.0`.
- Keep secret scanning and push protection enabled in your own forks.
- Credentials are managed by `gwscli auth`; this repository never stores OAuth clients
  or tokens, and the skills hand interactive login back to you.
- Review skill updates like code: a one-line diff in a description can change when the
  skill activates.
