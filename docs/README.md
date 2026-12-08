# docs

Planning docs for this project, numbered in the order they were written. Read them in order to see how the project got here.

This folder is the one `AGENTS.md` names as `PLANS_DIR` (`docs` unless the project changed it).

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
5. Build: the local model carries out the plan's task cards, then the diff is reviewed.
6. Refine: simplify without changing behavior.
7. Review: add your own fixes to the review file, then fix them.
8. Launch: security review, fixes, then the launch checklist.

## Prompts

| Prompt | What it does | Writes |
| --- | --- | --- |
| `frame-code` | Drafts the goal from an existing codebase | `01-goal.md` |
| `frame-audit` | Audits and tightens a goal you wrote | revises `01-goal.md` |
| `research-goal` | Researches what it takes to build the goal | `NN-research.md` or `NN-<topic>-research.md` |
| `research-code` | Studies a prior codebase | `NN-codebase-research.md` |
| `research-market` | Researches competitors and alternatives, with sources | `NN-competitors-research.md` |
| `research-system` | Studies one part of this codebase | `NN-<subsystem>-research.md` |
| `research-bug` | Hunts the causes of a bug | `NN-<bug>-research.md` |
| `research-merge` | Merges several research files into one | `NN-research.md` |
| `scope` | Proposes phases, features, and the release line | `NN-scope.md` |
| `plan` | Writes an implementation plan ending in task cards | `NN-<feature>-plan.md` |
| `notes` | Addresses every NOTE: in a doc | revises that doc |
| `concise` | Cuts needless words from a doc | revises that doc |
| `diff-review` | Reviews the branch diff against the plan | `NN-<feature>-review.md` |
| `refine` | Writes task cards that simplify code without changing behavior | task cards |
| `fix` | Turns the items in a review or research doc into task cards | task cards |
| `cards` | Turns any numbered list into task cards | task cards |
| `review` | Reviews one card's diff against the card | findings, fixes as task cards |
| `security` | Audits the codebase for security issues | `NN-security-review.md` |
| `launch` | Lists every step to launch a version | `NN-launch-<version>.md` |

The stages run as Gemini prompts from `gemini/prompts/` in your gemini-local-setup clone (`~/Documents/gemini-local-setup`); see its PROTOCOL.md. The local model carries out task cards with `do.sh`.
