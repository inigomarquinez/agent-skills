---
name: calendar-event
description: Create an event in Google Calendar with title, start and end time, calendar, location, description, reminders and attendees. Use when asked to schedule, book or add a meeting, appointment or reminder to Google Calendar.
license: MIT
compatibility: Requires gcalcli 4.5+ authenticated with Google Calendar (gcalcli init) and network access.
metadata:
  author: inigomarquinez
  version: "2.0"
---

# Create a Google Calendar event

## Preflight

Check that the tool and the credentials are ready before asking for event details:

```bash
gcalcli --version
gcalcli list
```

- If `gcalcli` is missing, stop and tell the user to install it
  (`pipx install gcalcli` or `pip install gcalcli`).
- If `gcalcli list` fails with an authentication error, ask the user to run
  `gcalcli init`. Never ask for their Google password.

`gcalcli list` also prints the calendar names to use in `--calendar`.

## Workflow

1. **Collect**: title, start, end, calendar, location, description/agenda, reminder,
   attendees. Only title, start and end are required.
2. **Resolve the dates** to `YYYY-MM-DD HH:MM` in the user's time zone. If the date or
   time is ambiguous ("Tuesday" when today is Tuesday, no hour given), ask.
3. **Confirm in one line** before writing: `Architecture review — Wed 2 Dec 2026,
   10:00-11:00 (Work)`. Wait for a yes.
4. **Create the event** with the command below. Always pass `--noprompt`, otherwise
   gcalcli opens an interactive prompt and the command hangs.
5. **Report** the title, time and calendar. If the user wants proof, run
   `gcalcli agenda "YYYY-MM-DD" "YYYY-MM-DD"`.

## Command

```bash
gcalcli add \
  --calendar "Work" \
  --title "Architecture review" \
  --when "2026-12-02 10:00" \
  --end "2026-12-02 11:00" \
  --where "Room 3" \
  --description "Agenda:
- API boundaries
- Migration plan" \
  --reminder "15m popup" \
  --noprompt
```

## Options

| Flag                        | Required | Notes                                                              |
| --------------------------- | -------- | ------------------------------------------------------------------ |
| `--title`                   | Yes      | Event summary.                                                      |
| `--when`                    | Yes      | Start, `YYYY-MM-DD HH:MM`, local time zone.                         |
| `--end`                     | Yes      | End, same format. Alternative: `--duration` in minutes.             |
| `--calendar`                | No       | Exact name from `gcalcli list`. Defaults to the primary calendar.   |
| `--where`                   | No       | Location.                                                           |
| `--description`             | No       | Agenda or notes. Accepts newlines.                                  |
| `--reminder`                | No       | `"15m popup"`, `"1h email"`, `"10"` (minutes). Repeatable.          |
| `--default-reminders`       | No       | Use the calendar defaults instead of `--reminder`.                  |
| `--who`                     | No       | Attendee email. Repeat the flag for several people.                 |
| `--allday`                  | No       | All-day event; `--duration` is then measured in days.               |
| `--noprompt`                | Always   | Never let gcalcli ask interactively.                                |

## Edge cases

- **Recurring events** are not supported by `gcalcli add`. Say so and offer a single
  occurrence, or create the event and let the user set the recurrence in the web UI.
- **Adding attendees may send invitations** depending on the account settings. Warn the
  user before using `--who`.
- **Time zones**: gcalcli uses the machine's local zone for naive times. If the user
  gives a different zone, convert it and state the zone in the confirmation.
- **Never delete or edit** existing events. This skill only creates; use `gcalcli edit`
  or `gcalcli delete` only if the user asks explicitly and confirms the event.
