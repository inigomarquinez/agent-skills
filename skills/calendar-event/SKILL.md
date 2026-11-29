---
name: calendar-event
description: Create an event in Google Calendar with title, start and end time, calendar, location, description, attendees, reminders, recurrence and Google Meet, using the official Google Workspace CLI. Use when asked to schedule, book or add a meeting, appointment or reminder to Google Calendar.
license: MIT
compatibility: Requires gwscli (Google Workspace CLI) 1.0+, an OAuth client configured with gwscli auth setup, and this command authorized with gwscli auth login calendar create_event. Scope calendar. Network access to Google APIs.
metadata:
  author: inigomarquinez
  version: "3.0"
---

# Create a Google Calendar event

Uses `gwscli`, Google's official Workspace CLI. Authentication is incremental: this
skill needs only the `calendar` scope, granted per command.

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
  gwscli auth login calendar create_event
  ```

## Workflow

1. **Collect**: summary, start, end, calendar, location, description, attendees,
   reminders. Only summary, start and end are required.
2. **Resolve the times** as ISO 8601 in the user's local zone, with **no UTC offset and
   no trailing `Z`**: `2026-12-02T10:00:00`. Add `--timeZone` with an IANA name (for
   example `Europe/Madrid`) **only** when the user names a time zone. If the date or
   time is ambiguous, ask before creating anything.
3. **Resolve the calendar** when the user names one: `gwscli calendar list_calendars`,
   then pass the matching `calendarId`. Omit it to use the primary calendar.
4. **Confirm in one line**: `Architecture review — Wed 2 Dec 2026, 10:00-11:00 (Work)`.
   Wait for a yes.
5. **Create the event** with the command below.
6. **Report** the `htmlLink` from the JSON output so the user can open it.

## Command

```bash
gwscli calendar create_event \
  --summary "Architecture review" \
  --startTime "2026-12-02T10:00:00" \
  --endTime "2026-12-02T11:00:00" \
  --calendarId "primary" \
  --location "Room 3" \
  --description "Agenda:
- API boundaries
- Migration plan" \
  --attendees "ana@example.com"
```

## Options

| Flag                    | Required | Notes                                                             |
| ----------------------- | -------- | ----------------------------------------------------------------- |
| `--summary`             | Yes      | Event title.                                                       |
| `--startTime`           | Yes      | ISO 8601, local time, no offset, no `Z`.                           |
| `--endTime`             | Yes      | Same format, later than the start.                                 |
| `--calendarId`          | No       | From `list_calendars`. Defaults to the primary calendar.           |
| `--location`            | No       | Free text.                                                         |
| `--description`         | No       | Agenda or notes. Can contain HTML.                                 |
| `--attendees`           | No       | Email; repeat the flag for several people.                         |
| `--timeZone`            | No       | IANA name, only when the user names a time zone.                   |
| `--addGoogleMeetUrl`    | No       | Creates a Meet link.                                               |
| `--visibility`          | No       | `default`, `public`, `private`.                                    |
| `--allDay`              | No       | All-day event; times are treated as midnight.                      |
| `--recurrenceData`      | No       | `RRULE:`/`RDATE:`/`EXDATE:` strings, repeatable.                   |
| `--notificationLevel`   | No       | Defaults to `ALL`, which emails attendees.                         |

## Reminders

The calendar defaults are used unless you pass `--useDefaultReminders=false` or
`--overrideReminders`. The exact reminder string is documented by the CLI itself: run
`gwscli calendar create_event --help` before using either flag, and never invent the
format.

## Edge cases

- **Attendees are notified by default** (`--notificationLevel ALL`). If the user only
  wants to block time, do not add attendees; say so explicitly.
- **Recurring events** are supported through `--recurrenceData`, for example
  `--recurrenceData "RRULE:FREQ=WEEKLY;BYDAY=MO"`.
- **Time zones**: passing an offset in `--startTime` or `--endTime` is wrong unless the
  user stated the offset. Use `--timeZone` instead.
- **Never edit or delete** existing events. `update_event` and `delete_event` exist;
  use them only when the user asks explicitly and confirms the target event.
