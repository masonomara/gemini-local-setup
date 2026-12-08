<!-- Pack: the files along the symptom's path. Paste the device or server error below. Save with: save-doc.sh <bug>-research -->
Symptom: <symptom>
Error: <the device or server error text>

Work from the attached pack. If you need a file that isn't in it, list the paths and stop. Find out why. Trace the flow responsible end to end, including every code path that can produce this behavior, retries, and concurrent paths. Look for every cause, not just the first.

Before blaming code, check deployed state: is every migration, server function, and config change the code depends on actually deployed to the target environment, and does the server return the fields the code expects? Use the project's own commands for this (see AGENTS.md); for Supabase, `supabase migration list --remote`. You can't run them: list the deployed-state checks I should run and paste back, and stop until I do.

You're done when every path that can produce the symptom has been traced. Reply with the doc only, as your instructions say, with a short name for the bug as its topic. List each confirmed bug as a numbered item with file:line, the sequence of events that triggers it, and a proposed fix. Then list suspected issues you couldn't confirm, marked unconfirmed.
