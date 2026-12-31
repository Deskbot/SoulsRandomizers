# AGENTS.md

This is a personal fork of [thefifthmatt/SoulsRandomizers](https://github.com/thefifthmatt/SoulsRandomizers),
used mainly for Sekiro. It has two goals:

1. `master` is the build the owner actually plays with, containing every finished feature.
2. Each feature is offered to the maintainer as its own PR, to accept or reject individually.

## Remotes

- `upstream`: the maintainer's repository. Fetch only, never push.
- `github`: the owner's fork.

If `upstream` is missing: `git remote add upstream https://github.com/thefifthmatt/SoulsRandomizers.git`

## Branches

| Branch | Based on | Contents | In master? |
|---|---|---|---|
| `master` | | Upstream, plus finished features, plus this file | |
| `fix/sekiro-param-name-case` | `upstream/master` | Fixes a crash when generating Sekiro | Yes |
| `feature/sekiro-docker-build` | `upstream/master` | Build the Sekiro app with Docker | Yes |
| `feature/sekiro-keep-crickets` | `upstream/master` | Checkbox to not randomise crickets | Yes |
| `feature/sekiro-keep-old-dragons` | `upstream/master` | Checkbox to not randomise Old Dragons (Divine Dragon, phase 1) | Yes |
| `feature/sekiro-drop-rates` | `master` | Changes to enemy drop rates | **No, unfinished** |

Keep this table up to date when adding, merging or dropping a branch.

## Rules

- **One feature per branch**, branched from `upstream/master` so that its PR contains nothing else.
  `feature/sekiro-drop-rates` is an exception for now; rebase it before offering it as a PR:
  `git rebase --onto upstream/master master feature/sekiro-drop-rates`
- **Change a feature on its own branch**, then merge that branch into `master` with `--no-ff`.
  Don't commit feature code directly to `master`, or the PR branch will fall behind.
- **Only merge finished features** into `master`. The owner decides when one is finished.
- **Files only for this fork** (this file and `CLAUDE.md`) belong on `master` and must not reach a PR branch.
- **To update from upstream**, merge `upstream/master` into `master`. Don't rebase `master`.
  Only update a PR branch if it conflicts with upstream or needs something new from it.
- **If a PR is accepted**, merge upstream into `master`, then delete the branch.
  If it is rejected, keep the branch, because `master` still uses it.
- New behaviour should be opt-in through the UI, so that the default output stays the same as upstream.
- Ask before pushing, opening a PR, or rewriting a branch that has been pushed.

## Upstream's contribution rules

Read [CONTRIBUTING.md](CONTRIBUTING.md) before preparing a PR. In particular:

- LLMs must not be used to create substantial pieces of code, and any LLM use must be disclosed.
- PR descriptions, GitHub comments and the disclosure must be written by a human in their own words.
  Don't draft them for the owner. A list of facts about the change is fine.
- Raising an issue first is encouraged, especially for new UI options.
- Match the existing style (e.g. explicitly typed variables), and don't touch unrelated code.

## Adding a Sekiro option

A checkbox in `RandomizerCommon.WinForms/SekiroForm.Designer.cs` is enough to create an option. The control's
`Name` is the option name, read as `opt["name"]`. Saving, loading and the config hash are handled generically.
Names containing `default` are ignored. The files use CRLF line endings.

`dists/Base/enemy.txt` lists every enemy. Its `Class` decides whether an enemy is randomised, and options can
override it in `RandomizerCommon/Enemy/EnemyRandomizer.cs` (search for `headlessmove`).

## Building

`docker/sekiro/build.sh` builds the app. See [README.md](README.md).
