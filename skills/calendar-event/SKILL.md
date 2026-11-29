---
name: calendar-event
description: Create an event in the user's macOS Calendar with a title, start and end time, calendar, location, alarm and agenda notes. Use when asked to schedule, book or add a meeting, appointment or reminder to the calendar.
license: MIT
compatibility: Requires macOS with Calendar.app. The first run triggers a macOS Automation permission prompt for the process that runs osascript.
metadata:
  author: inigomarquinez
  version: "1.0"
---

# Create a calendar event

## Workflow

1. **Collect the details**: title, start, end (or start plus duration), calendar,
   location, agenda, and an optional reminder.
2. **Resolve the dates yourself** from the conversation and today's date. Use
   `YYYY-MM-DDTHH:MM` in the machine's local time zone. Never guess an ambiguous time:
   if the user says "Tuesday" and today is Tuesday, or the time is missing, ask.
3. **Ask only for what blocks creation**: title, start and end. Everything else is
   optional. Do not create placeholder events.
4. **Confirm in one line** before writing anything:
   `Architecture review — Tue 2 Dec 2026, 10:00-11:00 (Work)`. Wait for a yes.
5. **Run the script** and report the event UID it prints.
6. If Calendar.app rejects the request, the script explains why (unknown calendar,
   invalid date, missing permission). Relay the message; do not retry blindly.

## Command

```bash
osascript scripts/create-event.applescript \
  "Architecture review" \
  "2026-12-02T10:00" \
  "2026-12-02T11:00" \
  "Work" \
  "Room 3" \
  "Agenda:\n- API boundaries\n- Migration plan" \
  15
```

## Arguments

| # | Argument       | Required | Notes                                                        |
| - | -------------- | -------- | ------------------------------------------------------------ |
| 1 | Title          | Yes      | Shown as the event summary.                                   |
| 2 | Start          | Yes      | `YYYY-MM-DDTHH:MM`, local time zone.                          |
| 3 | End            | Yes      | Same format, strictly later than the start.                   |
| 4 | Calendar       | No       | Exact calendar name. Empty means the first writable calendar. |
| 5 | Location       | No       | Free text.                                                    |
| 6 | Notes / agenda | No       | Use the literal `\n` for line breaks.                         |
| 7 | Alarm minutes  | No       | `15` shows a reminder 15 minutes before. `0` disables it.     |

## Time zones

The script reads naive times in the machine's time zone. If the user gives a time in a
different zone, convert it first and say which zone you used in the confirmation line.

## Limitations

- **Attendees cannot be added** through Calendar.app's AppleScript interface. Say so and
  offer to create the event with the details in the notes, or to draft an `.ics` file the
  user can send.
- **All-day events and recurrence are not supported** by this script.
- Existing events are never modified or deleted; the script only creates.

## Example requests

- "Book a 45 minute call with the design team tomorrow at 9."
- "Create the sprint review on Thursday 16:00-17:00 in the Work calendar, reminder 10
  minutes before, agenda: demo, metrics, next steps."
