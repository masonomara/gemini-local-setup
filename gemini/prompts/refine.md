<!-- Pack: the folder to refine and every file that imports from it. Save the reply to a temporary file for cards.sh -->
Refactor <folder> for readability, as task cards. Behavior must stay identical: no changes to UI, API, or data.

Work from the attached pack. If you need a file that isn't in it, such as a file that imports these, list the paths and stop. Find dead and duplicated code, anything more complex than it needs to be, and components that do the same job. Turn each change into task cards, at most 3 files each, ordered so each one leaves the whole repo passing. Every card's Goal ends with "Behavior must stay identical." and its Check runs the tests and typecheck from AGENTS.md. Use `refine-<folder>` as the plan file on each card.

Reply with the cards only, under the heading `# Cards: refine <folder>`. After the cards, under the heading `## Left alone`, list anything you considered but left alone, with the reason.
