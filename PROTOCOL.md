# How to Run the Build Process on the Work Mac

Dec 8, 2026 · @Mason O'Mara

Gemini (Neon, in the Gemini web app, through the `build-planner` skill) does all planning, research, diagnosis and review. A local Qwen 35B in OpenCode carries out task cards. Nothing uses Claude or Anthropic services.

Set up the Mac once and each project once, then run the eight stages in order. The files in this repo are the source of truth: copy them, don't retype them. The kit's clone lives at `~/Documents/gemini-local-setup`.

## Quick reference

Gemini can't read the repo, run commands or save files, so you carry context in and docs out. Every stage is the same loop:

1. **Pack:** `pack.sh <name> <files or folders>` writes one Markdown file to the Desktop. It holds the repo's file tree, `AGENTS.md`, the docs index, the task-card template and the files you named.
2. **Ask:** start a new chat with Neon, type `/build-planner` and pick the skill, upload the pack, and paste the stage's prompt from `gemini/prompts/`. Each prompt's first line says what to pack. If Gemini asks for more files, run `pack.sh` again with them.
3. **Save:** copy Gemini's reply, then `save-doc.sh <topic>-<type>` writes it to the next numbered doc. Add your `NOTE:` lines, and for `notes`, pack the doc and ask again. Commit the docs yourself.
4. **Do,** for plans and fix lists:
   1. `cards.sh docs/NN-x-plan.md` splits the cards out to `~/do-cards/`.
   2. From a feature worktree, run `do.sh ~/do-cards/NN-x-plan-*.md`. It runs the cards in order on the current branch and stops at the first one that isn't DONE.
5. **Review:** `review-pack.sh <card> <base>` bundles the card, the RESULT block and the diff. Upload it with the review prompt. Gemini's findings become new cards.

The Gemini app takes at most 10 files per prompt, and each file in an uploaded folder counts. A pack is one file.

| Stage | Prompt (`gemini/prompts/`) | You end with | Gate |
| --- | --- | --- | --- |
| 1. Frame | `frame-code` or `frame-audit` | `01-goal.md` | Every open question answered |
| 2. Research | `research-goal`, `-code`, `-market`, `-system`, `-bug`; then `research-merge` if there are several | `NN-research.md` | Your notes resolved |
| 3. Scope | `scope` | `NN-scope.md` | Features ticked, release line agreed |
| 4. Plan | `plan`, then `notes` until clean | `NN-<feature>-plan.md` | No `NOTE:` left |
| 5. Build | none: `cards.sh`, `do.sh`; then `diff-review` | commits, `NN-<feature>-review.md` | Every card DONE and reviewed |
| 6. Refine | `refine` | commits with no behavior change | Tests pass |
| 7. Review | `fix`, and `review` per card | ticked review file | Every item ticked |
| 8. Launch | `security`, then `fix`, then `launch` | `NN-launch-X-Y-Z.md` | Your items confirmed |

Stages 4–7 repeat for each feature above the release line.

## Sessions

**One new chat for each stage prompt, with Neon and `/build-planner`.** Each prompt works from the pack you upload, so old chat adds noise. Stay in the same chat only to follow up on what that chat just made: the second pack `plan` asks for, `notes` and `concise` on its doc, or errors you paste back. A review needs a chat that didn't write the plan.

**Commits.** The local model commits code once its card's Check passes and the gate accepts it. You commit docs: `git add docs && git commit -m "<file name>"`.

## File naming

Every doc is `NN-<topic>-<type>.md`, where NN is the next unused two-digit number in the plans folder. The full rules are in `docs/README.md`. Gemini starts each doc with `save as: <topic>-<type>`; pass that to `save-doc.sh`, which picks the number and drops that line.

```text
docs/
  01-goal.md
  02-codebase-research.md
  03-competitors-research.md
  04-research.md                  merged from 02 and 03
  05-scope.md
  06-notifications-plan.md
  07-notifications-review.md
  08-security-review.md
  09-launch-0-1-0.md
```

**The plans folder is one setting.** `AGENTS.md` has a line `PLANS_DIR=docs`. `pack.sh` and `save-doc.sh` read it, and Gemini sees it in every pack. If a work repo already uses `docs/` for something else, set it to a dedicated folder such as `docs/plans` at project setup. Wherever this runbook and the prompts say `docs/`, read your plans folder.

## Machine setup (once)

1. **The local model.** oMLX with only the 35B loaded, at a 131k window, and OpenCode 2.4.4 from the v2 install script, not Homebrew: `curl -fsSL https://opencode.ai/v2/install | bash -s -- --version 2.4.4`. Both are already done on your work Mac. No GPU memory step is needed on 48 GB.
2. **The kit:**

   ```bash
   git clone https://github.com/masonomara/gemini-local-setup ~/Documents/gemini-local-setup
   mkdir -p ~/bin ~/do-cards ~/do-logs
   chmod +x ~/Documents/gemini-local-setup/bin/*.sh
   for f in ~/Documents/gemini-local-setup/bin/*.sh; do ln -sf "$f" ~/bin/; done
   ```

   Make sure `~/bin` is on your PATH. If `which pack.sh` prints nothing, add `export PATH="$HOME/bin:$PATH"` to `~/.zshrc`. This replaces the `~/bin/do.sh` from earlier tests.
3. **OpenCode config and card rules.** Back up the current files, then install the kit's versions. Fill in the oMLX API key from `~/.omlx/settings.json`. The example config has no `instructions` entry, and the 19 old stage commands get moved aside, because the local model never runs a stage:

   ```bash
   cp ~/.config/opencode/opencode.jsonc ~/opencode-config-backup.jsonc
   cp ~/.config/opencode/AGENTS.md ~/opencode-AGENTS-backup.md 2>/dev/null
   cp ~/Documents/gemini-local-setup/opencode/opencode.jsonc.example ~/.config/opencode/opencode.jsonc
   cp ~/Documents/gemini-local-setup/opencode/AGENTS.md ~/.config/opencode/AGENTS.md
   mv ~/.config/opencode/commands ~/opencode-commands-unused 2>/dev/null
   ```

   Then check it: `opencode run --model omlx/qwen35-fast "Reply with only the word ready."`
4. **The skill.** Gemini replaced Gems with skills. Build the upload folder, then upload it:

   ```bash
   skill.sh
   ```

   That writes `~/Desktop/build-planner/` with `SKILL.md` and three reference files: the docs rules (`docs-readme.md`) and both templates. Then, at gemini.google.com:
   1. Open **Settings → Skills** (or **Customize → Skills**), click **Create → Upload**, and pick the `build-planner` folder. The folder name must match the skill name.
   2. Review it, click **Create**, and check that it shows as active.
   3. In a new chat, pick Neon in the model menu and check for the line saying your Vydia chats aren't used to improve Google's models.

   To update the skill after a kit change, run `skill.sh` again, then **Skill actions → Replace skill** with the new folder. Uploading only works in the web and Mac apps.

## Project setup (once per work project)

1. **Copy the kit's project files,** from the project root:

   ```bash
   cp -Rn ~/Documents/gemini-local-setup/{docs,scripts,AGENTS.md} . && mkdir -p docs/screenshots
   ```

   `-n` keeps any file the project already has; merge those by hand. If the repo already has a `docs/` folder for other things, use a dedicated plans folder instead:

   ```bash
   mkdir -p docs/plans/screenshots
   cp -Rn ~/Documents/gemini-local-setup/docs/. docs/plans/
   cp -Rn ~/Documents/gemini-local-setup/{scripts,AGENTS.md} .
   ```

   Then change the line in `AGENTS.md` to `PLANS_DIR=docs/plans`.
2. **Fill in `AGENTS.md`:** the stack, the real commands, the package manager, the deployed-state check, the layout, and the folders with no test setup. The local model and Gemini both read it.
3. **Install the gate.** First run `git config core.hooksPath`.
   - **If it prints nothing:** `ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit`. That link is local to your machine.
   - **If it prints a path, such as `.husky`:** add the line `./scripts/pre-commit.sh` to that folder's `pre-commit`. That file is committed, so the gate then runs on teammates' commits too; agree on it first.

   Then test it: `./scripts/pre-commit.sh; echo "exit: $?"` should end in `exit: 0` on a clean checkout. If the tests need services this Mac doesn't run, adjust `EDIT PER PROJECT`. If the full test suite is slow, run only the affected package's tests there: the gate runs once for every card.
4. **Commit the kit:** `git add docs scripts AGENTS.md && git commit -m "Set up gemini-local workflow"`.
5. **Test the pipeline end to end** on a branch:
   1. Run `git checkout -b smoke`.
   2. Write a one-file card by hand and save it as `~/do-cards/smoke.md`. Pick one unclear local variable in one file:

      ```markdown
      ## Task smoke · 1. Rename one variable
      - Goal: rename the local variable `<x>` in `<function>` to `<clearName>`
      - Files: <path/to/file>
      - Steps: 1. In <path/to/file>, rename `<x>` to `<clearName>` in its declaration and every use. Change nothing else.
      - Check: `<the typecheck command from AGENTS.md>`
      - Done when: <path/to/file> has no variable named `<x>`, and the Check passes
      - Out of scope: every other file; Don't push
      ```
   3. Run `do.sh ~/do-cards/smoke.md`.
   4. Confirm the output says `RESULT: DONE` and `git log --oneline -1` shows a commit starting `smoke:`.
   5. Run `review-pack.sh ~/do-cards/smoke.md HEAD~1`, upload `~/Desktop/review-smoke.md` in a new `/build-planner` chat with `review.md`, and expect "Matches the card".
   6. Delete the branch: `git checkout - && git branch -D smoke`.

## Updating a project set up with an older kit

Pull `~/Documents/gemini-local-setup`. The prompts, scripts and card rules update for every project at once. You only need to run `skill.sh` and replace the skill, and re-copy `opencode/AGENTS.md` if it changed. For the committed files, run `diff -rq ~/Documents/gemini-local-setup/docs docs`, `diff ~/Documents/gemini-local-setup/AGENTS.md AGENTS.md` and `diff -r ~/Documents/gemini-local-setup/scripts scripts`. Copy over anything the project hasn't customized, and commit.

## The stages

All of these run in a new chat with Neon, starting with `/build-planner`.

| Stage | You pack | Prompt (`gemini/prompts/`) | Then |
| --- | --- | --- | --- |
| 1. Frame | Key entry points, schema, README (or your draft `01-goal.md`) | `frame-code` / `frame-audit` | `frame-code`: `save-doc.sh goal`, which gives `01-goal.md` in a new project. `frame-audit`: `pbpaste > docs/01-goal.md`. Then add notes, `notes` |
| 2. Research | `01-goal.md` (plus the folder or bug path) | `research-*`, then `research-merge` | `save-doc.sh <topic>-research`, notes |
| 3. Scope | `01-goal.md` and the merged research | `scope` | `save-doc.sh scope`, notes |
| 4. Plan | Goal and scope, then the files Gemini asks for | `plan` | `save-doc.sh <feature>-plan`, notes, commit |
| 5. Build | Nothing; the cards are in the plan | None | `cards.sh docs/NN-<feature>-plan.md`, then `do.sh ~/do-cards/NN-<feature>-plan-*.md &` in the feature worktree |
| 5b. Diff review | `review-pack.sh docs/NN-<feature>-plan.md main` | `diff-review` | `save-doc.sh <feature>-review` |
| 6. Refine (optional) | The folder | `refine` | Save the reply to a temporary file, then run `cards.sh` and `do.sh` on it |
| 7. Review | The review doc and the files it names | `fix` | Same as 6. Per card: `review-pack.sh` and `review`. Tick each item in the review doc once its card passes review |
| 8. Launch | Auth, API, migrations, config | `security`, then `launch` | `save-doc.sh security-review`, `fix` for its cards, `save-doc.sh launch-X-Y-Z` |

For `notes` and `concise`, Gemini returns the whole doc. Save it over the old one with `pbpaste > docs/NN-....md`, not `save-doc.sh`, which would give it a new number.

For stages 6 and 7, saving the cards to a temporary file looks like this: `pbpaste > /tmp/07-themes-fixes.md && cards.sh /tmp/07-themes-fixes.md && do.sh ~/do-cards/07-themes-fixes-*.md`.

**`do.sh` reports DONE when the model committed with a passing Check, not when the work matches the card.** In testing, the local model was given a card for a file that didn't exist; it created the file and reported DONE. Review each card's diff before you build on it.

**If `do.sh` stops:**

- **BLOCKED with errors in files the card doesn't list:** the cards are in the wrong order. Paste the errors into the plan chat and ask for corrected cards.
- **BLOCKED for any other reason:** upload the review pack with the log and ask Gemini for a fixed card.
- **Never let the local model diagnose a bug on its own.** In earlier tests it invented a cause.

Logs are in `~/do-logs/<card id>.log`. Find the report with `grep -A6 '^RESULT:' ~/do-logs/<card id>.log`; OpenCode prints the diff after it.

For the next release, write a new scope doc and run stages 4–8 again.

## Shortcuts

Use the smallest path that still puts a review before code merges.

| Situation | Steps |
| --- | --- |
| Small change (one or two files) | 1. Branch. 2. Pack the files, describe the change in a `/build-planner` chat, and ask for task cards. 3. Save them to a temporary file, then `cards.sh` and `do.sh`. 4. `review-pack.sh` and `review`. 5. Merge. |
| Bug with a known symptom | 1. Branch. 2. `research-bug`. 3. Delete any bug you doubt. 4. `fix` on the research doc in a new chat, then `cards.sh` and `do.sh`. 5. Merge. |
| One card-sized job | 1. Worktree. 2. Write the card into `~/do-cards/` from `docs/templates/task-card.md`. 3. `do.sh` it. 4. `review-pack.sh` and `review`. 5. Merge. |
| Independent features in the scope doc | 1. Confirm they share no files or dependencies. 2. Make a worktree and branch for each. 3. Run stages 4–7 in each, one `do.sh` at a time: there's one local model. 4. Merge one at a time, running the tests after each. |
| New feature on a live project | Run `scope` for a new scope doc with the feature, then stages 4–7. |

## When something goes wrong

| Symptom | Fix |
| --- | --- |
| Gemini's card names paths or commands that don't exist | The pack lacked `AGENTS.md` or the tree. Rerun `pack.sh` from the repo root; check that `AGENTS.md` names the package manager |
| Gemini says it saved or ran something | It can't. Save the reply yourself with `save-doc.sh` |
| `cards.sh` finds no cards | The plan doesn't use `## Task` headings. Ask Gemini to reformat them as its instructions say |
| Every card is BLOCKED by a typecheck in other files | The plan isn't expand-then-contract. Ask for re-ordered cards |
| Gemini forgets the rules | Check that the chat started with `/build-planner` and that the skill is active on the Skills page. After kit changes, run `skill.sh` and replace the skill |
| `do.sh` says DONE but the diff doesn't match the card | DONE means the Check passed and the commit went in. Upload `review-pack.sh` with `review`, and `git revert` the card's commit if it's wrong |
| Research reads like it came from memory | Rerun it with `Use web search and link every source.` Check that the sources are recent |
| The UI looks generic | Name the exact patterns to avoid in the plan prompt, and add each new default to the list |
| A card broke something | `git revert` its commit, add a `NOTE:` to the plan saying what broke, and ask the plan chat for a corrected card |
| A correct fix doesn't change the bug | Check what's deployed (migrations, server functions, config) before asking for another fix. `AGENTS.md` names the command |
| A doc got the wrong number | Rename it to the next unused number before anything refers to it |
| You lost your place | `ls docs` shows the last stage you started (highest number); `git log --oneline` shows the last commit within it |
| Every commit is refused right after setup | Run `./scripts/pre-commit.sh` to see which check fails. If it's a check the project doesn't have, edit `EDIT PER PROJECT` |
| The local model ignores the card rules | Check that `~/.config/opencode/AGENTS.md` and the project's `AGENTS.md` both exist, and that `~/.config/opencode/opencode.jsonc` has no `instructions` entry. Without a project `AGENTS.md`, OpenCode falls back to a `CLAUDE.md` in the repo, if a teammate committed one |
| The local model builds a test harness | Add the folder under "No test setup" in `AGENTS.md`, and fix the card, not the code |
