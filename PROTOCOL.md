# How to Run the Claude Code Build Process

Nov 29, 2026 · @Mason O'Mara

Do the setup once per project, then run the eight stages in order. Every file you need is at the end of this doc.

## Quick reference

| Stage | Command | You end with | Model · effort | Gate |
| --- | --- | --- | --- | --- |
| 1. Frame | `/frame-code` or `/frame-audit` | 01-goal.md | Opus · medium | Every open question answered |
| 2. Research | `/research-goal`, `-code`, `-market`, `-system`, `-bug`; `/research-merge` to combine | NN-topic-research.md | Opus · high (bugs: xhigh) | Your notes resolved |
| 3. Scope | `/scope` | NN-scope.md | Opus · medium | Phases ticked, release line agreed |
| 4. Plan | `/plan`, then `/notes` until clean | NN-feature-plan.md | Opus · high | No NOTE: left |
| 5. Build | `/build`, then `/diff-review`; or `/delegate` per task card (local model) | code, ticked plan, NN-feature-review.md | Opus · medium (small phases: Sonnet) | Boxes ticked, checks pass |
| 6. Refine | `/refine` | a diff with no behavior change | Opus · medium | Tests pass |
| 7. Review | `/fix`; or `/delegate` per task card (local model) | ticked review file | Sonnet or Opus · medium | Every fix ticked |
| 8. Launch | `/security`, `/fix`, `/launch` | NN-launch-X-Y-Z.md | Opus · high for `/security`, medium after | Your items confirmed |

At every stage: start a fresh session, end with a commit, and leave no question open.

## File naming

Name every doc `NN-<topic>-<type>.md`, where NN is the next unused two-digit number in `docs/`. Types are goal, research, scope, plan, and review; launch docs are `NN-launch-<version>.md`, dashes for dots. Numbers only go up, so the folder reads as the project's history.

```text
docs/
  README.md
  templates/goal-template.md
  01-goal.md
  02-codebase-research.md
  03-competitors-research.md
  04-research.md                  merged from 02 and 03
  05-scope.md
  06-notifications-plan.md
  07-notifications-review.md
  08-auth-plan.md
  09-auth-review.md
  10-security-review.md
  11-launch-0-1-0.md
  12-ui-plan.md
  13-ui-review.md
  14-launch-1-0-0.md
```

Commands pick the number. For a file you make by hand, run `ls docs` and take the next one. Never renumber or delete a doc; when two of the same type disagree, the higher number wins.

## One-time setup

About 15 minutes, all copy and paste.

- [ ] **Create the folders.** In the repo root: `mkdir -p docs/templates docs/screenshots .claude/commands`
- [ ] **Add CLAUDE.md.** Paste the CLAUDE.md block below into `CLAUDE.md` at the repo root. Claude reads it every session.
- [ ] **Add the docs README.** Paste its block into `docs/README.md`.
- [ ] **Add the templates.** Paste the goal template block into `docs/templates/goal-template.md` and the task card block into `docs/templates/task-card.md`.
- [ ] **Add the commands.** Paste each command block into the file its heading names, inside `.claude/commands/`. Or paste the whole section into Claude Code with `Create each file below exactly as written, at the path in its heading.`
- [ ] **Add a check hook.** Paste into Claude Code: `Add a Stop hook to .claude/settings.json that runs whichever of this project's typecheck, lint and test scripts exist once each time you finish responding. If any fails, block the stop and send the errors back to you so you fix them before handing back to me. Use stop_hook_active so it can't loop forever.` To confirm it fires, ask Claude to introduce one type error and then stop. The check runs once per response, so a 30-file change pays for one check, not 30.
- [ ] **Add the pre-commit gate.** `mkdir -p scripts`, paste its block into `scripts/pre-commit.sh`, run `chmod +x scripts/pre-commit.sh && ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit`, then edit the script's checks to the scripts this project has. It runs them on exactly what is staged and refuses the commit if any fails.
- [ ] **Confirm the commands load.** In a new session, type `/`. All 19 commands should appear (20 if you also added `discuss.md`).
- [ ] **Commit.** `git add -A && git commit -m "Set up Claude workflow"`

If a command or hook misbehaves, ask Claude Code how your version does it; these features change between releases.

## Machine setup (once per Mac)

Separate from the per-project setup. Personal Mac only for now; the work Mac version waits on the Gemini decision. `/delegate` needs all of it.

- [ ] **oMLX** with only the 35B loaded, at a 131k context window.
- [ ] **OpenCode 2.4.4**, from the v2 install script: `curl -fsSL https://opencode.ai/v2/install | bash -s -- --version 2.4.4`. Don't use Homebrew; it installs 1.x, which has a different config format.
- [ ] **The Do rules.** Paste its block below into `~/.config/opencode/AGENTS.md`. OpenCode reads it every run.
- [ ] **Card and log folders:** `mkdir -p ~/do-cards ~/do-logs`
- [ ] **The sysctl line:** `sudo sysctl iogpu.wired_limit_mb=28672`. This is for a 32 GB Mac: it lets the GPU use 28 GB and leaves macOS about 4 GB. It resets on reboot, so rerun it after each one.

## Every project, stage by stage

Start each stage in a fresh session with the model and effort from the quick reference. Claude commits code once its checks pass; you commit docs with `git add docs && git commit -m "<file name>"`.

### Stage 1: Frame

1. Pick your starting point:
   - **Existing code:** run `/frame-code`. Claude writes `docs/01-goal.md` and marks each claim (code) or (inferred).
   - **New project:** copy `docs/templates/goal-template.md` to `docs/01-goal.md`, fill it in, then run `/frame-audit`. Claude flags gaps and marks its additions (added).
2. Confirm or delete every (inferred) and (added) item.
3. Answer each Open Question in the file.
4. Add `NOTE:` lines where something is wrong, then run `/notes docs/01-goal.md`. Repeat until no notes remain.
5. Check that Success State holds 3–5 checks you could run yourself.
6. Commit `01-goal`.

### Stage 2: Research

1. Run the research you need; each command writes its own file:
   - `/research-goal`: what it takes to build the goal (approaches, architecture, libraries, risks)
   - `/research-code <repo URL and branches>`: a prior codebase
   - `/research-market`: competitors and alternatives, with web sources
   - `/research-system <subsystem>`: one part of the existing code
   - `/research-bug <symptom>`: a bug hunt, at effort xhigh
2. **Several research files:** run each in its own session, then run `/research-merge` in a new one. It writes one `NN-research.md` with a recommendation, agreements, conflicts and which side it picks, every source, and the decisions it needs from you. The inputs stay as the record; later stages read the merged file.
3. In the merged file, or your only file, write a `NOTE:` by each recommendation: keep, change, or reject, and why.
4. Run `/notes docs/NN-research.md` until clean.
5. If it reads long, run `/concise docs/NN-research.md`.
6. Commit `NN-research`.

### Stage 3: Scope

1. Run `/scope`. Claude writes `NN-scope.md`: phases in build order, features under each, and a release line.
2. Tick each feature you approve; delete the rest.
3. Check the release line: everything above it ships, everything below waits.
4. Add notes and run `/notes docs/NN-scope.md` until clean.
5. Commit `NN-scope`.

### Stage 4: Plan

Once per feature in the scope file, in build order.

1. Create a branch: `git checkout -b <feature>`
2. Run `/plan <feature>`. For UI work, name the patterns to avoid: `no cream backgrounds, no pill buttons, no numbered section labels`.
3. In `NN-<feature>-plan.md`, add `NOTE:` lines that correct assumptions, reject approaches, add constraints, or supply domain knowledge.
4. Run `/notes docs/NN-<feature>-plan.md`. Decide on any note Claude disagreed with.
5. Repeat 3–4 until you have nothing left to say.
6. Check that the plan ends with a checklist and a verification section copied from Success State.
7. Commit `NN-<feature>-plan`.

### Stage 5: Build

1. Run `/build docs/NN-<feature>-plan.md`, adding `phase 2` to build one phase at a time.
2. When Claude finishes a response, the hook runs the typecheck, lint and tests that exist and sends any errors back for Claude to fix. Claude ticks tasks as they pass and commits after each phase.
3. If it stops with a summary while tasks remain, paste: `Continue with the open items in the plan. If one is blocked, say what blocks it.` After two nudges on one task, find the blocker yourself.
4. Approve any CLAUDE.md line Claude proposes after a repeated mistake, if it's right.
5. With every box ticked, run `/diff-review <feature>` in a fresh session. Claude writes its findings to a new `NN-<feature>-review.md` and fixes nothing.

### Stage 6: Refine

1. Run `/refine @<folder>`, one folder at a time. Claude simplifies without changing behavior, tests after each file, and commits.
2. Read its list of what it merged and what it left alone.
3. Click through the affected screens.

### Stage 7: Review

1. Use the app as a user would. Add each problem as a numbered item under the "My review" heading in `NN-<feature>-review.md`.
2. Save screenshots of visual problems in `docs/screenshots/<feature>/` and name each in its item.
3. Run `/fix docs/NN-<feature>-review.md`. Claude turns the list into a checklist, writes a failing test before each bug fix where a test setup exists, then fixes, checks, ticks, and commits each item.
4. Answer the questions it left under conflicting items, then run `/fix` again.
5. With every box ticked, re-test the screens yourself.
6. Commit and merge: `git add docs && git commit -m "NN-<feature>-review" && git checkout main && git merge <feature>`

Repeat stages 4–7 for each feature above the release line.

### Stage 8: Launch

1. Run `/security`. Claude writes `NN-security-review.md` and fixes nothing.
2. Delete findings you disagree with, then run `/fix docs/NN-security-review.md`.
3. In a fresh session, run `/launch <version>`, such as `/launch 0.1.0`. Claude writes `NN-launch-0-1-0.md`, does its own items, and lists yours with exact steps.
4. Work through your items in order, confirming each before the next.
5. Commit and tag: `git add docs && git commit -m "NN-launch-0-1-0" && git tag v0.1.0`

For the next release, write a new scope file and run stages 4–8 again.

## Shortcuts

Use the smallest path that still puts a gate before code changes.

| Situation | Steps |
| --- | --- |
| Small change (one or two files, under an hour) | 1. Branch. 2. Switch Claude Code to plan mode and describe the change. 3. Correct its plan in chat. 4. Approve, let it build, check the result. 5. Merge. |
| Bug with a known symptom | 1. Branch. 2. Run `/research-bug <symptom>` at effort high. 3. Delete any bug you doubt. 4. Run `/fix docs/NN-<bug>-research.md`; Claude writes a failing test before each fix where a test setup exists. 5. Merge. |
| Independent features in the scope file | 1. Confirm they share no files or dependencies. 2. Ask Claude: `Create a git worktree and branch for each of <feature-a> and <feature-b>.` 3. Open a session in each worktree. 4. Run stages 4–7 in each. 5. Merge one at a time, running the tests after each. |
| New feature on a live project | Run `/scope` to write a new scope file with the feature, then stages 4–7. |
| A task card-sized job (personal Mac) | 1. Worktree. 2. `/delegate <task>`. 3. Read Claude's report, and do any device check. 4. Merge. |

## When something goes wrong

| Symptom | Fix |
| --- | --- |
| Claude stops with a summary while tasks remain | Paste `Continue with the open items in the plan. If one is blocked, say what blocks it.` After two nudges on one task, find the blocker yourself. |
| Claude reports "done" without testing | Check that CLAUDE.md has its Verification section and the hook fires. Then: `Run the real check for <task> and show me the output.` |
| Claude adds features, files, or tests you didn't ask for | Add them to Non-Goals in 01-goal.md or approve a CLAUDE.md line against them. Revert with `git checkout -- <file>`. |
| Research reads like it came from memory | Rerun it with `Use web search and link every source.` Check the sources are recent. |
| The UI looks generic | Name the exact patterns to avoid, and add each new default to the list. |
| A stage runs slow or expensive | Lower the effort one level before changing the prompt. |
| Answers miss detail on a hard problem | Raise the effort one level, or switch from Sonnet to Opus. |
| Claude skipped part of the plan | Run `/build` on the missed tasks in a fresh session. Compaction may have pushed the plan out of view; the file still has it. |
| A phase broke something | `git revert` its commit, add a `NOTE:` to the plan saying what broke, and rerun `/build` for that phase. |
| A doc got the wrong number | Rename it to the next unused number before anything refers to it. |
| You lost your place | Run `ls docs`: the highest number is the last stage you started. `git log --oneline` shows the last commit within it. |
| A correct fix doesn't change the bug | Check what's deployed (migrations, server functions, config) before writing another fix. |
| The gate refuses a commit | Read the error it prints, and send it back to the local model as one instruction. |
| The local model builds a test harness | The card is missing the "no test setup" note; fix the card, not the code. |

## Copy-paste: CLAUDE.md

Paste into `CLAUDE.md` at the repo root. Beyond scope and verification, it makes standing rules of the Claude Code habits: test-first bug fixes, commits after each finished unit of work, the naming rule, and proposed rules after repeated mistakes. Hooks, plan mode, worktrees, and fresh-session reviews are actions, so they live in the stage steps.

```markdown
# Working rules

## Scope
- Do what was asked. When it's done and checked, stop and report. Don't add features, tests, files, docs, or refactors that weren't asked for. If one would help, mention it at the end.
- Don't add error handling, fallbacks, or validation for cases that can't happen. Validate only at system boundaries: user input and external APIs.
- Don't create helpers or abstractions for one-time operations or hypothetical future needs.
- Don't add comments or docstrings to code you didn't change. Comment only logic that isn't self-evident.
- No `any`. Use `unknown` only at system boundaries, and narrow it right away.

## Verification
When you change code that can be run, built, or type-checked, run a real check that exercises the change before you report it done: the project's tests, the type-checker, the build, or the changed command itself. A syntax-only check, or a check command that failed to start, doesn't count. If the only thing missing is the project's declared dependencies, install them with the project's own package manager and lockfile. Never use sudo or the system package manager. If no real check can run, say which one you didn't run and why, instead of reporting the change as done.

A change to native code (Objective-C, Swift, Kotlin) isn't checked until the native build compiles.

## Tests
- When fixing a bug, first write a test that fails because of the bug, then fix the code until it passes. If no test setup exists for that code, say so. Move the logic into a tested package if that's natural; otherwise use the typecheck and the named screen as the check. Don't build a test harness unless asked.
- Never delete, skip, or weaken a test to make it pass. If a test looks wrong, say so and leave it alone.

## Debugging
- If a bug depends on stored or server data, get the device or server error before diagnosing. Code alone can't show it.
- If a correct code fix doesn't change the symptom, check what's deployed (migrations, server functions, config) before writing another fix.

## Docs
- Planning docs live in docs/, as described in docs/README.md.
- Name each new doc NN-<topic>-<type>.md, where NN is the next unused two-digit number in docs/ and type is goal, research, scope, plan, or review. Launch docs are NN-launch-<version>.md, with dashes for dots: 11-launch-0-1-0.md.
- Never renumber or delete a doc. When two docs of the same type disagree, the higher number wins.
- Tick each task in a plan or review file as soon as it's done and checked, so work can resume after context compaction.

## Git
- When a unit of work I asked for is done and its checks pass (a plan phase, a refine pass, a fix), commit it. Name the doc file and what changed in the message.
- Don't push, merge, rebase, or force anything unless I ask.

## Files
- Delete any temporary scripts or helper files you created before you finish.

## Research
- Check specifics that may have changed since your training, such as library APIs, versions, and pricing, with web search, even when you feel confident.

## Improving these rules
- When I correct the same kind of mistake twice, propose a one-line addition to this file that would prevent it. Don't edit this file without my yes.
```

## Copy-paste: docs/README.md

```markdown
# docs

Planning docs for this project, numbered in the order they were written. Read them in order to see how the project got here.

## Naming

- Every doc is `NN-<topic>-<type>.md`. NN is the next unused two-digit number in this folder.
- Types: `goal`, `research`, `scope`, `plan`, `review`. Launch docs are `NN-launch-<version>.md`, with dashes for dots.
- The goal and a merged research file have no topic: `01-goal.md`, `04-research.md`.
- Numbers only go up. Never renumber or delete a doc.
- When two docs of the same type disagree, the higher number wins.
- `templates/` holds templates. `screenshots/<feature>/` holds screenshots for review files.

## Workflow

1. Frame: write the goal.
2. Research: one or more research files, merged if there are several.
3. Scope: phases, features, and the release line.
4. Plan: one plan per feature, annotated with NOTE: until clean.
5. Build: implement the plan, then review the diff.
6. Refine: simplify without changing behavior.
7. Review: add your own fixes to the review file, then fix them.
8. Launch: security review, fixes, then the launch checklist.

## Commands

| Command | What it does | Writes |
| --- | --- | --- |
| `/frame-code` | Drafts the goal from an existing codebase | `01-goal.md` |
| `/frame-audit` | Audits and tightens a goal you wrote | edits `01-goal.md` |
| `/research-goal` | Researches what it takes to build the goal | `NN-research.md` or `NN-<topic>-research.md` |
| `/research-code <repo, branches>` | Studies a prior codebase | `NN-codebase-research.md` |
| `/research-market` | Researches competitors and alternatives, with sources | `NN-competitors-research.md` |
| `/research-system <subsystem>` | Studies one part of this codebase | `NN-<subsystem>-research.md` |
| `/research-bug <symptom>` | Hunts the causes of a bug | `NN-<bug>-research.md` |
| `/research-merge [files]` | Merges several research files into one | `NN-research.md` |
| `/scope` | Proposes phases, features, and the release line | `NN-scope.md` |
| `/plan <feature>` | Writes an implementation plan with a checklist | `NN-<feature>-plan.md` |
| `/notes <file>` | Addresses every NOTE: in a doc | edits that file |
| `/build <plan file> [phase]` | Implements a plan, ticking and committing as it goes | code, ticks the plan |
| `/diff-review <feature>` | Reviews the branch diff against the plan | `NN-<feature>-review.md` |
| `/refine <folder>` | Simplifies code without changing behavior | code |
| `/fix <file>` | Fixes every item listed in a review or research file | code, ticks the file |
| `/security` | Audits the codebase for security issues | `NN-security-review.md` |
| `/launch <version>` | Lists every step to launch, and does Claude's share | `NN-launch-<version>.md` |
| `/concise <file>` | Cuts needless words from a doc | edits that file |
| `/delegate <task>` | Writes a task card, hands it to the local model, reviews the result | `~/do-cards/<id>.md`, code via the local model |
```

## Copy-paste: docs/templates/goal-template.md

```markdown
# [Project Name] Goal

<!-- Specific beats long. Delete bonus sections that don't apply. Anything unknown goes under Open Questions, not into a guess. -->

## Project Context (core)

What is this, who is it for, and what problem does it solve? What exists today, and what's broken or missing? What must the app do?

> _Example: A lightweight tool for restaurant managers to track daily inventory. Today it's a shared spreadsheet that breaks when several people edit at once. The app lets staff log counts per item, flags items below a threshold, and gives managers a daily summary._

## Non-Goals (core)

What this project deliberately won't do, even where it seems natural. Treat this as the scope fence.

> _Example:_
> _- No ordering or supplier integration_
> _- No email notifications; managers check the dashboard_
> _- One organization only; no multi-tenant support_

## User Roles (core)

Each type of user: how they sign in, what they can and cannot do, what they're supposed to do, and the account fields that matter (email, display name, avatar).

> _Example:_
> _- **Admin**: created manually; creates, edits, and archives items; sees all inventory logs; cannot delete other admins._
> _- **Staff**: signs up with email and password; logs counts for their assigned location; cannot edit item definitions or see other locations._

## User Flows (core)

Step-by-step sequences from what brings the user in to the outcome: what changed in the data or the UI. Cover every key use case, and give each flow its main failure path.

> _Example: Staff logs an inventory count_
> _1. Staff opens the app and lands on their location's inventory list._
> _2. Staff taps an item to open the count form._
> _3. Staff enters the quantity and optionally a note._
> _4. Staff taps Submit: the count is saved, and the row shows the new quantity and timestamp._
> _5. If the quantity is below threshold, the row is flagged red._
> _Failure: the device is offline on submit, so the form keeps the entry and shows "Not saved, retry"._

## Screens (core)

Every screen with its route, the data it shows, and the actions it offers. Describe non-obvious inputs and their constraints.

> _Example:_
> _- **`/` Inventory List**: items for the user's location, sorted by category. Each row: name, quantity, threshold, last updated, flag. Tapping a row opens the count form. Managers see a location switcher._
> _- **`/items/[id]` Count Entry**: item name and current count at top; quantity input; optional note; Submit; Cancel returns without saving._
>
> _Field constraints:_
> _- Quantity: integer, 0–9999_
> _- Note: optional, max 280 characters_
> _- Location: single select from the locations table_

## Key Mutations (core)

Every important write: create, update, or delete. Mark any that touch several tables or must succeed or fail together.

> _Example:_
> _- Create count (staff submits a quantity)_
> _- Update threshold (admin changes the low-stock level)_
> _- Create item (admin)_
> _- Archive item (admin; keeps historical counts). Must be atomic: the item and its open flags change together._

## Success State (core)

3–5 checks that prove the app works. Each one says what to do, what you should see, and where to look. Every plan copies these as its finish line.

> _Example:_
> _- [ ] Staff submits a count: the row shows the new quantity and timestamp, and a new row appears in `inventory_counts`._
> _- [ ] An item below threshold is flagged red and stays flagged after a refresh._
> _- [ ] Admin archives an item: it leaves the list, and its past counts remain, marked archived._

## First Release (core)

Which flows and screens must work before strangers use the app, and what can wait.

> _Example: The staff count flow, the inventory list, and admin item editing ship first. The daily summary and location switcher can follow._

## Stack and Conventions (core)

Languages, frameworks, database, auth, hosting, and conventions to follow. Say which choices are fixed and which are open to recommendation.

> _Example: Expo and TypeScript; Supabase for Postgres, auth, and storage; builds through EAS. Writes that touch several tables are Postgres functions called through RPC. Fixed: Supabase. Open: state management._

## Experience Principles (bonus)

What good UX, DX, and AX mean for this project, in terms you could check. For UI, name the patterns to avoid.

> _Example:_
> _- UX: logging a count takes under 10 seconds, one-handed, on a phone._
> _- DX: one command runs the app locally; no setup beyond copying `.env.example`._
> _- AX: each module has one job, and its folder has a short README an agent reads first._
> _- Avoid: cream backgrounds, pill-shaped buttons, numbered section labels._

## Business Rules (bonus)

Invariants and edge cases the system must enforce: things that would be bugs if violated.

> _Example:_
> _- A staff member submits at most one count per item per shift_
> _- Quantity cannot be negative_
> _- Deleting an item archives it, so historical counts survive_

## Constraints (bonus)

Hard technical or operational limits.

> _Example:_
> _- Must work on mobile; staff use phones on the floor_
> _- Must stay usable on a weak connection_

## Sample Data (bonus)

Representative rows showing what real data looks like and how it's normalized. Used for seeding and for checking the schema.

> _Example:_
> _- Item: `{ name: "Olive Oil (1L)", category: "Dry Goods", unit: "bottles", threshold: 5 }`_
> _- Count: `{ item_id: ..., quantity: 3, note: "found two in back storage", submitted_by: ..., submitted_at: "2024-01-15T14:32:00Z" }`_

## Algorithm (bonus)

Any non-trivial calculation (scoring, ranking, matching, pricing), described precisely enough to test.

> _Example:_
> _- ELO update: K=32; expected score = 1 / (1 + 10^((opponent_rating - player_rating) / 400))_

## Third-Party Integrations (bonus)

Each external service, what the app uses it for, and what happens when it's down.

> _Example:_
> _- Resend for low-stock emails to managers; if it fails, the alert still shows on the dashboard_
> _- Cloudinary for item photos; if it fails, items show a placeholder_

## Open Questions (core)

Anything undecided or unknown. Add to this list instead of guessing; each item says what it blocks.

> _Example:_
> _- [ ] Can a staff member belong to two locations? Blocks: User Roles, schema._
```

## Copy-paste: docs/templates/task-card.md

The card format `/plan` and `/delegate` both use.

```markdown
## Task <plan file> · <phase or item>
- Goal: <one sentence; for a bug, the confirmed root cause>
- Files: <paths, at most 3>
- Steps: <numbered, concrete>
- Check: <exact command, or the screen to open>
- Done when: <observable result>
- Out of scope: <what not to touch; always "Don't push">
```

## Copy-paste: scripts/pre-commit.sh

Edit the lines marked `EDIT PER PROJECT`.

```sh
#!/bin/sh
# Checks exactly what is staged. Install: ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit
before=$(git rev-parse -q --verify refs/stash)
git stash push --keep-index --include-untracked -q -m pre-commit-check
after=$(git rev-parse -q --verify refs/stash)
run() {
  # EDIT PER PROJECT: only scripts that exist in package.json
  pnpm -s typecheck || return 1
  pnpm -s test || return 1
  # EDIT PER PROJECT: compile native code when native files change, e.g.
  # if git diff --cached --name-only | grep -q '^apps/mobile/ios/'; then
  #   xcodebuild ... build > /dev/null 2>&1 || return 1
  # fi
}
run; status=$?
[ "$before" != "$after" ] && git stash pop -q
[ $status -ne 0 ] && echo "pre-commit: checks failed on the staged files; commit refused." >&2
exit $status
```

## Copy-paste: ~/.config/opencode/AGENTS.md

Machine setup, not per project. The rules the local model follows on every task card.

```markdown
## Doing a task
- Do only the task you were given. If it needs a change outside its listed files, stop and say so.
- Never create or edit docs other than ticking the task's box.
- If there is no test setup for the code you're changing, say so, skip test-first, and use the typecheck and the named screen as the check. Don't build a test harness.
- When the check passes, commit and stop.
```

## Copy-paste: slash commands

One file per command in `.claude/commands/`. Text after the command replaces `$ARGUMENTS`. File names follow the CLAUDE.md naming rule, so no command hard-codes a number.

### frame-code.md

```markdown
---
description: Draft 01-goal.md from an existing codebase
---
Read this project's code until you can explain what it does, who uses it, and how data moves through it. Then write docs/01-goal.md using docs/templates/goal-template.md.

Mark every claim with its source: (code) if you saw it in the code, (inferred) if you're reading it from names or structure. Put anything you can't support under Open Questions. Don't invent user roles, business rules, or integrations the code doesn't show. Leave out bonus sections that don't apply instead of filling them with placeholders.

$ARGUMENTS
```

### frame-audit.md

```markdown
---
description: Audit and tighten a goal you wrote for a new project
---
I wrote docs/01-goal.md for a new project. There's no code yet. Audit it before we research or plan.

Compare it against docs/templates/goal-template.md and judge each section by one test: could you write an implementation plan from it without guessing? Flag:
- core sections that are missing or thin
- success checks that aren't observable ("works well", "feels fast")
- flows that don't end in a concrete change to data or UI
- roles, rules, or constraints that contradict each other
- writes a flow implies that Key Mutations doesn't list
- scope that Non-Goals doesn't fence

Then edit 01-goal.md: tighten the wording, fill a gap only where the answer follows from what I wrote, and mark each addition (added). Put every decision you need from me under Open Questions, each with what it blocks. Don't add features I didn't describe, and don't start research or planning.

End with a short summary: the three gaps that would hurt the plan most.

$ARGUMENTS
```

### research-goal.md

```markdown
---
description: General research on what it takes to build the goal
---
Read docs/01-goal.md in depth until you understand what the product must do, for whom, and what counts as done. Then research what it takes to build it: architecture options, the data model, libraries and services worth using, the hardest parts, and the main risks. Use web search for current libraries, versions, and pricing rather than your training knowledge, and link each source.

Focus: $ARGUMENTS

Write a new research doc in docs/ (topic from the focus above, or none if there isn't one): your recommendation first, then the options you weighed and why, then open questions for me. Separate what you verified from what you're inferring.
```

### research-code.md

```markdown
---
description: Study a prior codebase
---
Read docs/01-goal.md first so the research is aimed at it.

Study this codebase: $ARGUMENTS. For each branch named, note what it does differently and whether it's worth keeping. If the branches are independent, use a subagent per branch.

Write a new research doc in docs/ with topic "codebase": how it works today, what's worth keeping, what's broken or overbuilt, and open questions for me. Cite file paths for each claim.
```

### research-market.md

```markdown
---
description: Research competitors and alternatives, with sources
---
Read docs/01-goal.md, then research how others solve this problem. Use web search for current products, features, and pricing rather than your training knowledge, and link each source.

Cover 4–6 comparable products: what each does well, what we should copy, where we can do better, and what that means for the technical build and for UX, DX, and AX.

As you go, keep competing hypotheses about the best approach in a scratch section at the end of the doc, with your confidence in each and what would change it.

Extra focus: $ARGUMENTS

Write a new research doc in docs/ with topic "competitors": your recommendation first, then the evidence. Separate what you verified from what you're inferring.
```

### research-system.md

```markdown
---
description: Study one part of this codebase
---
Study $ARGUMENTS in this codebase: how its data is created, stored, changed, and shown; every place in the code that touches it; and how it connects to the rest of the system.

Write a new research doc in docs/ with the subsystem as its topic. Cover how it works, the edge cases it handles, the ones it doesn't, and anything that looks fragile, with file:line references. Don't change code.
```

### research-bug.md

```markdown
---
description: Hunt the causes of a bug from its symptom
---
Symptom: $ARGUMENTS

Find out why. Trace the flow responsible end to end, including every code path that can produce this behavior, retries, and concurrent paths. Look for every cause, not just the first.

Before blaming code, check deployed state: are all migrations applied to the target environment (supabase migration list --remote), and does the server return the fields the code expects?

You're done when every path that can produce the symptom has been traced. Write a new research doc in docs/ with a short name for the bug as its topic. List each confirmed bug as a numbered item with file:line, the sequence of events that triggers it, and a proposed fix. Then list suspected issues you couldn't confirm, marked unconfirmed. Don't change code.
```

### research-merge.md

```markdown
---
description: Merge several research docs into one
---
Merge these research docs: $ARGUMENTS. If none are named, use every research doc written since the latest scope doc (or since 01-goal.md, if there is no scope doc).

Write one new research doc in docs/ with no topic. Structure it as:
1. Recommendation
2. Where the inputs agree
3. Where they conflict: each side, which you'd pick, and why
4. Facts and findings that appear in only one input
5. Decisions I need to make, each with what it blocks

Keep every source link and file:line reference. Don't drop a fact because only one input has it. Leave the input docs unchanged.
```

### scope.md

```markdown
---
description: Propose phases, features, and the release line
---
Read docs/01-goal.md and the latest research doc, including my notes. Write a new scope doc in docs/: the feature list in phases, in build order. Use this structure:

# Scope

## Phase 1: <name>
Delivers: <what users can do at the end of this phase>

- [ ] **<Feature>**: <what it does>
  - Depends on: <features, or none>
  - Size: S / M / L
  - First release: yes / no

(repeat for each phase)

---
**First public release line**: <why the product meets First Release in 01-goal.md here>
---

Place the release line where the product first meets First Release in 01-goal.md, with later phases below it. Mark features that share no files or dependencies as "independent". Don't plan implementation yet.

$ARGUMENTS
```

### plan.md

```markdown
---
description: Write an implementation plan for one feature
---
Feature: $ARGUMENTS

Read docs/01-goal.md and the latest scope doc first. Then read the source files involved, including ones this request doesn't name: callers, tests, schema, config. Base every step on code you've read, and cite file paths.

Write a new plan doc in docs/ with the feature as its topic. Include: the approach and why, alternatives you rejected, files to change, code snippets for the non-obvious parts, how we'll verify it (copy the relevant Success State checks from 01-goal.md, plus tests and commands), and risks. If the feature has UI, follow Experience Principles in 01-goal.md. End with a checklist of phases, and each task as a task card in the format of docs/templates/task-card.md, touching at most 3 files, so any task can be handed to /delegate. Don't implement yet.
```

### notes.md

```markdown
---
description: Address every NOTE in a doc
---
I added notes to $ARGUMENTS, each starting with NOTE:. Address every note: update the doc, then delete the note. If you disagree with one, leave it and add your reasoning beneath it. Don't implement anything.
```

### build.md

```markdown
---
description: Implement a plan, ticking and committing as you go
---
Implement $ARGUMENTS. Tick each task in the plan doc when it's done and checked, and commit at the end of each phase. Keep working until everything in scope is done. Stop only when you can't continue without me, or before a risky step: migrations, deleting data, or anything that touches external services.
```

### diff-review.md

```markdown
---
description: Review a branch's diff against its plan
---
Review the diff between this branch and main against the latest plan doc for: $ARGUMENTS. Report bugs, missed tasks, and changes outside the plan, with file:line.

Write the findings as a numbered list in a new review doc in docs/, with the feature as its topic. Leave a heading "My review" at the end for me to add my own items. Don't fix anything.
```

### refine.md

```markdown
---
description: Simplify code without changing behavior
---
Refactor $ARGUMENTS for readability. Behavior must stay identical: no changes to UI, API, or data.

First read every file there and everything that imports them. Then remove dead and duplicated code, simplify anything more complex than it needs to be, and merge components that do the same job. Run the tests and typecheck after each file, and commit when the pass is done.

At the end, list what you merged, and anything you considered but left alone, with the reason.
```

### fix.md

```markdown
---
description: Fix every item listed in a review or research doc
---
Fix the items listed in $ARGUMENTS. Screenshots for visual items are in docs/screenshots/.

First turn the list into a checklist: under each item, add the files it touches and the check that proves it (a test, the typecheck, or the affected screen). Then fix them in order. For each bug, write a failing test first where a test setup exists (see CLAUDE.md, Tests). After each item, run its check, tick it, and commit. If an item conflicts with 01-goal.md or with another item, add a question under it and carry on with the rest.

Fix one item per session when items touch different areas.
```

### security.md

```markdown
---
description: Audit the codebase for security issues
---
Audit this codebase for security issues: missing auth checks on writes, data visible across roles, secrets in code or logs, unvalidated input at system boundaries, and unsafe dependencies. $ARGUMENTS

Write each finding as a numbered item with file:line, severity (high, medium, low), and a proposed fix, in a new review doc in docs/ with topic "security". Don't fix anything.
```

### launch.md

```markdown
---
description: List every step to launch a version, and do Claude's share
---
Version: $ARGUMENTS

Read docs/01-goal.md and the latest scope doc. Write a new launch doc in docs/ for this version: everything between now and public launch, in order. Split it into what you can do here, and then do those, and what only I can do: accounts, payments, secrets, DNS, app store submissions, legal. For each of my items, give exact steps: where to go, what to click, what to paste, and how to confirm it worked. Mark anything that blocks later steps.

As part of what you can do here, confirm every migration is applied to production and every server function and worker is deployed. List any gap as a blocking item.
```

### concise.md

```markdown
---
description: Cut needless words from a doc
---
Edit $ARGUMENTS for concision. Cut words that carry nothing, and keep every fact, file path, and decision. Use the active voice, positive statements, and specific nouns and verbs. Keep the original voice: no flourishes, no breezy tone. Delete sections that repeat others.
```

### delegate.md

```markdown
---
description: Write a task card, hand it to the local model in the background, then review the result
---
Task: $ARGUMENTS

Read the task and the code it touches. Write a task card to ~/do-cards/<short-id>.md using docs/templates/task-card.md. Put "Don't push" under Out of scope. If the cause may depend on stored or deployed state, name the evidence that would confirm it before any edit.

Then run in the background:
opencode run --model omlx/qwen35-think --auto "Do the task in ~/do-cards/<short-id>.md." > ~/do-logs/<short-id>.log 2>&1

When it finishes, review the new commits and diff against the card, and read the log. Report the commit, files changed, whether it matches the card, and any blocker. Don't edit code yourself.
```
