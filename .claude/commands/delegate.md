---
description: Write a task card, hand it to the local model in the background, then review the result
---
Task: $ARGUMENTS

Read the task and the code it touches. Write a task card to ~/do-cards/<short-id>.md using docs/templates/task-card.md. Put "Don't push" under Out of scope. If the cause may depend on stored or deployed state, name the evidence that would confirm it before any edit.

Then run in the background:
opencode run --model omlx/qwen35-think --auto "Do the task in ~/do-cards/<short-id>.md." > ~/do-logs/<short-id>.log 2>&1

When it finishes, review the new commits and diff against the card, and read the log. Report the commit, files changed, whether it matches the card, and any blocker. Don't edit code yourself.
