---
name: gmail-draft
description: Create a draft email in Gmail with recipients, subject and body, without sending it. Use when asked to draft, write or prepare an email in Gmail so the user can review it in the Drafts folder before sending.
license: MIT
compatibility: Requires Python 3.9+ (standard library only), IMAP enabled in Gmail, a Google app password and network access to imap.gmail.com.
metadata:
  author: inigomarquinez
  version: "1.0"
---

# Create a Gmail draft

This skill only ever creates a draft. It never sends, replies or deletes.

## Credentials

The script reads two environment variables:

- `GMAIL_ADDRESS`: the full Gmail address.
- `GMAIL_APP_PASSWORD`: a 16-character app password from
  <https://myaccount.google.com/apppasswords> (requires 2-step verification and IMAP
  enabled in Gmail settings).

If they are missing, ask the user to export them in the shell. Never ask the user to
paste the app password into the chat, and never print it.

## Workflow

1. **Collect** the recipients, subject, body and tone. `--to` is the only required field.
2. **Write the body** as plain text, matching the requested tone and length. Do not
   invent facts, figures, dates or links: ask for anything that is missing.
3. **Confirm** the draft in a compact form: recipients, subject and a one-line summary.
4. **Create the draft** with the command below.

5. **Report** that the draft is in Gmail > Drafts, and remind the user that it has not
   been sent.

## Command

```bash
python3 scripts/create_draft.py \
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

| Flag          | Required | Notes                                                    |
| ------------- | -------- | -------------------------------------------------------- |
| `--to`        | Yes      | Recipient. Repeat the flag for several recipients.        |
| `--cc`        | No       | Repeatable.                                               |
| `--bcc`       | No       | Repeatable.                                               |
| `--subject`   | No       | Plain text, no newlines.                                  |
| `--body`      | Yes      | Plain-text body. Use `--body-file` for long text.         |
| `--body-file` | Yes      | Read the body from a file (Markdown is sent as plain text).|
| `--dry-run`   | No       | Print the MIME message and exit without connecting.       |

`--body` and `--body-file` are mutually exclusive; one of them is required.

## Edge cases

- **Attachments, HTML formatting, threads and replies are not supported.** Tell the user
  and create a plain-text draft they can enrich in Gmail.
- **Login failed**: the app password is wrong, expired, or IMAP is disabled. Point the
  user to Gmail settings > Forwarding and POP/IMAP.
- **Drafts folder not found**: Gmail may be localised (`[Gmail]/Borradores`); the script
  looks it up by the `\Drafts` attribute, so this usually means IMAP is disabled.
- Never store the credentials in a file inside a repository. If the user asks to save
  them, suggest their shell profile or a password manager.
