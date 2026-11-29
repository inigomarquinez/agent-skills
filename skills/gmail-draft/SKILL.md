---
name: gmail-draft
description: Create a draft email in Gmail with recipients, subject, plain-text or HTML body and attachments, using the official Google Workspace CLI, without sending it. Use when asked to draft, write or prepare an email in Gmail so the user can review it in Drafts before sending.
license: MIT
compatibility: Requires gwscli (Google Workspace CLI) 1.0+, an OAuth client configured with gwscli auth setup, and this command authorized with gwscli auth login gmail create_draft. Scope gmail.compose. Network access to Google APIs.
metadata:
  author: inigomarquinez
  version: "2.0"
---

# Create a Gmail draft

Uses `gwscli`, Google's official Workspace CLI. This skill creates drafts only: it
never sends, replies or deletes. `gwscli gmail send_message` exists and is out of
scope.

## Preflight

```bash
command -v gwscli
gwscli version
gwscli auth status
```

- If `gwscli` is missing, point the user to
  <https://developers.google.com/workspace/guides/workspace-cli>. Do not install it
  silently.
- If authentication fails, **stop and hand off**. `gwscli auth setup` and
  `gwscli auth login` are interactive and block on stdin, so they deadlock in a
  script. Ask the human to run this in their terminal:

  ```text
  gwscli auth login gmail create_draft
  ```

## Workflow

1. **Collect**: recipients (`to`, plus `cc`/`bcc` if needed), subject, body, tone, and
   whether the Gmail signature should be appended.
2. **Write the body** as plain text. Do not use Markdown: the CLI sends `--body`
   literally. Use `--htmlBody` only when the user asks for rich formatting.
3. **Ask for anything that is missing.** Never invent facts, figures, dates, names,
   attachments or links.
4. **Confirm** in a compact form: recipients, subject and a one-line summary.
5. **Create the draft** with the command below.
6. **Report** the `viewUrl` from the JSON output, and remind the user that nothing has
   been sent.

## Command

```bash
gwscli gmail create_draft \
  --to "ana@example.com" \
  --cc "team@example.com" \
  --subject "Migration plan: next steps" \
  --body "Hi Ana,

Thanks for the review. Here are the next steps we agreed on:
- Freeze the schema on Friday.
- Run the backfill over the weekend.

Best,
Inigo"
```

## Options

| Flag                   | Required | Notes                                                          |
| ---------------------- | -------- | -------------------------------------------------------------- |
| `--to`                 | Yes      | Recipient email; repeat the flag for several people.            |
| `--cc` / `--bcc`       | No       | Same format as `--to`.                                          |
| `--subject`            | No       | Defaults to an empty subject.                                   |
| `--body`               | Yes      | Plain text. No Markdown.                                        |
| `--htmlBody`           | No       | HTML body; `--body` becomes the plain-text alternative.         |
| `--attachments`        | No       | File paths; 25 MB combined maximum. Repeatable.                 |
| `--replyToMessageId`   | No       | Replies in the original thread and appends the body to it.      |
| `--includeSignature`   | No       | Appends the Gmail web signature. Off by default.                |

## Edge cases

- **Attachments over 25 MB** cannot be sent: upload to Drive and put the link in the
  body instead.
- **Replies**: use `--replyToMessageId` with the original message ID from
  `gwscli gmail get_thread`; do not fabricate one.
- **HTML**: `--htmlBody` takes real tags (`<p>`, `<ul>`, `<b>`). If both `--body` and
  `--htmlBody` are given, `--body` is the plain-text alternative, not an addition.
- Never call `send_message`, and never store OAuth credentials in a repository file.
