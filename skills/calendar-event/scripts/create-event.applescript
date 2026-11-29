-- create-event.applescript
--
-- Creates an event in Calendar.app on macOS.
--
-- Usage:
--   osascript create-event.applescript <title> <start> <end> \
--     [calendar] [location] [notes] [alarm-minutes]
--
-- Dates use the format YYYY-MM-DDTHH:MM in the machine's local time zone.
-- Use the literal sequence \n inside <notes> to insert line breaks.

on run argv
	if (count of argv) < 3 then error "Usage: osascript create-event.applescript <title> <start> <end> [calendar] [location] [notes] [alarm-minutes]" number 1

	set eventTitle to item 1 of argv
	if eventTitle is "" then error "The event title cannot be empty." number 1

	set startDate to my isoToDate(item 2 of argv)
	set endDate to my isoToDate(item 3 of argv)
	if endDate is less than or equal to startDate then error "The end date must be later than the start date." number 1

	set calendarName to ""
	if (count of argv) >= 4 then set calendarName to item 4 of argv
	set eventLocation to ""
	if (count of argv) >= 5 then set eventLocation to item 5 of argv
	set eventNotes to ""
	if (count of argv) >= 6 then set eventNotes to my replaceText(item 6 of argv, "\\n", linefeed)
	set alarmMinutes to 0
	if (count of argv) >= 7 then set alarmMinutes to (item 7 of argv) as integer

	tell application "Calendar"
		set targetCalendar to missing value
		set writableNames to {}

		repeat with aCalendar in calendars
			if writable of aCalendar is true then
				set aName to (name of aCalendar) as text
				set end of writableNames to aName
				if calendarName is "" then
					if targetCalendar is missing value then set targetCalendar to aCalendar
				else if aName is calendarName then
					set targetCalendar to aCalendar
				end if
			end if
		end repeat

		if targetCalendar is missing value then
			if calendarName is "" then
				error "No writable calendar found in Calendar.app." number 2
			else
				error "Calendar '" & calendarName & "' not found. Writable calendars: " & my joinList(writableNames, ", ") number 2
			end if
		end if

		tell targetCalendar
			set newEvent to make new event with properties {summary:eventTitle, start date:startDate, end date:endDate, location:eventLocation, description:eventNotes}
			if alarmMinutes > 0 then
				set alarmInterval to 0 - alarmMinutes
				tell newEvent to make new display alarm at end of display alarms with properties {trigger interval:alarmInterval}
			end if
			set eventUID to (uid of newEvent) as text
		end tell

		reload calendars
	end tell

	return eventUID
end run

on isoToDate(isoText)
	set normalized to my replaceText(isoText, " ", "T")
	if (count of normalized) < 16 then error "Invalid date '" & isoText & "'. Expected YYYY-MM-DDTHH:MM." number 1

	set theDate to current date
	set day of theDate to 1
	set year of theDate to (text 1 thru 4 of normalized) as integer
	set month of theDate to (text 6 thru 7 of normalized) as integer
	set day of theDate to (text 9 thru 10 of normalized) as integer
	set hours of theDate to (text 12 thru 13 of normalized) as integer
	set minutes of theDate to (text 15 thru 16 of normalized) as integer
	set seconds of theDate to 0
	return theDate
end isoToDate

on replaceText(theText, searchString, replacement)
	set previousDelimiters to AppleScript's text item delimiters
	set AppleScript's text item delimiters to searchString
	set theItems to text items of theText
	set AppleScript's text item delimiters to replacement
	set theText to theItems as text
	set AppleScript's text item delimiters to previousDelimiters
	return theText
end replaceText

on joinList(theList, separator)
	set previousDelimiters to AppleScript's text item delimiters
	set AppleScript's text item delimiters to separator
	set joined to theList as text
	set AppleScript's text item delimiters to previousDelimiters
	return joined
end joinList
