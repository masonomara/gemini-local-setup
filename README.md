# gemini-local-setup

A kit for running the eight-stage build process on the work Mac.
Gemini (Neon, through the Build Planner Gem) plans, researches, diagnoses and reviews; a local Qwen 35B in OpenCode carries out task cards.
`bin/` scripts carry context to Gemini and run the cards; `gemini/` holds the Gem's instructions and one prompt per stage.
Each project gets `docs/`, `scripts/pre-commit.sh` and `AGENTS.md`; everything else runs from this clone at `~/Documents/gemini-local-setup`.
[PROTOCOL.md](PROTOCOL.md) is the runbook: machine setup, project setup, and every stage.
