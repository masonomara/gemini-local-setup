<!-- Pack: 01-goal.md and the scope doc; then a second pack of the files Gemini asks for. Save with: save-doc.sh <feature>-plan -->
Feature: <feature>

Work from the attached pack. Read the goal and the scope doc first. Before planning, list every
source file you need to see (callers, tests, schema, config) as exact paths from the file tree,
and stop. I'll send a second pack.

Then write the plan: the approach and why, alternatives you rejected, files to change, code
snippets for the non-obvious parts, how we'll verify it (the relevant Success State checks from
the goal, plus exact commands from AGENTS.md), and risks. End with the plan as task cards,
ordered expand-then-contract so every card leaves the whole repo passing. Reply with the doc
only, as your instructions say.
