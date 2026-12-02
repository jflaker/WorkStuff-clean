# Problem record

Use when several incidents share one unknown cause, or one incident keeps coming back. The problem record tracks finding and fixing the cause. The incidents stay separate.

## Work note, open the problem

```
Short description: <service or app> - <recurring symptom>
Opened from: <incident number> and <number of related incidents>
First seen: <date> Last seen: <date>
Frequency: <how often it happens>
Users and sites affected: <count or list>
Impact: <what users cannot do>
Workaround: <steps, or "none yet">
Known so far: <facts only>
Suspected cause: <hypothesis, marked as a guess>
Assigned to: <group or name>
Next step: <what will be checked first>
```

## Work note, investigation update

```
Update on <date time>
Checked: <what you looked at, such as event logs, recent changes, monitoring>
Found: <result>
Ruled out: <what it is not>
Next step: <action> Owner: <name or group> Due: <date>
Related incidents linked: <numbers>
```

## Work note, root cause found

```
Root cause: <plain description>
Evidence: <logs, tests, or changes that show it>
Permanent fix: <what will remove the cause>
Change needed: <change request number, or "none">
Workaround until fixed: <steps>
```

## Work note, resolution

```
Resolved on: <date time>
Fix applied: <what was done>
Confirmed by: <monitoring or user checks over <number> days>
Knowledge article: <article number>
Incidents to close or update: <numbers>
Lessons learned: <what to change in monitoring, runbooks, or process>
```

## Customer-visible comment, linked incident

```
Hello <first name>, your ticket is linked to a wider problem record because other people reported the same issue. The team is working on the cause. In the meantime, <workaround>. We will update this ticket when a permanent fix is in place.
```

## Reminders

- Link every related incident to the problem record.
- Keep the workaround current so first-line staff can use it.
- Do not close the problem until the fix is confirmed over time, not just once.
