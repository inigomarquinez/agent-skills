---
name: git-release
description: Prepare a Git release by summarising the changes since the last tag, proposing a semantic version bump, and drafting the release notes. Use when asked to cut a release, bump a version, write a changelog, or publish GitHub release notes.
license: MIT
compatibility: Requires git and a POSIX shell. The GitHub CLI (gh) is optional and only needed to publish the release.
metadata:
  author: inigomarquinez
  version: "1.0"
---

# Prepare a release

## Before you start

Stop and ask the user if any of these is true:

- The working tree is dirty (`git status --short` is not empty).
- The project already uses an automated release tool (`release-please`, `semantic-release`,
  `changesets`). Follow that tooling instead of tagging by hand.
- The repository has no commits since the last tag.

## Workflow

1. **Inspect the state**

   ```bash
   git status --short
   git describe --tags --abbrev=0
   ```

2. **Collect the changes**

   ```bash
   sh scripts/changelog.sh
   ```

   Use `sh scripts/changelog.sh --all` when the repository has no tags yet.

3. **Decide the version** from the commit types:

   | Change                                              | Bump  |
   | --------------------------------------------------- | ----- |
   | `type!:` or `BREAKING CHANGE` in the body           | major |
   | `feat:`                                             | minor |
   | `fix:`, `perf:`, `refactor:`, `docs:`, `chore:`      | patch |

   Before `1.0.0`, prefer patch for fixes and minor for features, and list breaking
   changes explicitly in the notes.

4. **Propose, then wait.** Show the current version, the next version, the grouped
   changelog and the full notes. Do not create a tag until the user approves.

5. **Tag and push** after approval:

   ```bash
   git tag -a vX.Y.Z -m "vX.Y.Z"
   git push origin vX.Y.Z
   ```

6. **Publish** only if the user asked for it and `gh auth status` succeeds:

   ```bash
   gh release create vX.Y.Z --title "vX.Y.Z" --notes-file RELEASE_NOTES.md
   ```

   Delete the notes file afterwards if it was created only for the release.

## Release notes format

```markdown
## vX.Y.Z

### Breaking changes

- Short description (#123)

### Features

- Short description (#123)

### Fixes

- Short description (#123)
```

Omit empty sections. Reference issues and pull requests when the commit message
contains them; never invent a reference.

## Guardrails

- Never rewrite, delete or force-push an existing tag.
- Never commit, edit `package.json` versions or open a pull request unless the user asks.
- Keep the notes factual: only report what the commits say, without speculation about
  impact.
