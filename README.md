# atomic-steps

A Claude Code skill for people who want to **understand** the code Claude writes for them, not just approve it.

Plan mode gives you a big plan, and executing it gives you one big diff. You understand some of it and skim the rest. **atomic-steps** breaks the plan into small steps and implements them one at a time. After each step Claude shows you the diff, explains it and answers your questions, then waits for you to **commit** or **discard** before it moves on.

## How it works

1. **Split the plan.** Claude rewrites the plan as small steps. Each step does one thing, touches about 1-3 files, changes roughly 150 lines or fewer, and has its own check (a test, a command, or "open X and you'll see Y"). You see a short table of steps, not the whole plan, and can reorder, split or merge them.
2. **One step at a time.** Claude implements a single step, runs its check, and stops with a report:

   ```
   ### Step 3/8: Add retry helper  (+42 -3, 2 files)

   What changed
   - Failed API calls now retry up to 3 times before giving up
   - The sync job uses the new helper instead of calling fetch directly

   Why this way
   - Exponential backoff instead of a fixed delay, so a struggling server isn't hammered

   The diff
   src/api/retry.ts (new) ...
   src/api/client.ts:41 ...

   Worth a look
   - client.ts:58 now swallows the 3rd error and logs it. Is that what you want?

   Check: PASS 12 tests

   Next: commit | discard | change <what> | ask anything | split | pause
   ```

3. **You decide.** Ask questions and request changes as many times as you like. Each change is shown as a small new diff. When you're happy, say **commit**. Not happy? Say **discard**.

## Install

### Claude Code: as a plugin

```
/plugin marketplace add ramim94/atomic-steps
/plugin install atomic-steps@atomic-steps
```

Restart Claude Code after installing.

### Claude Code: manually

```bash
git clone https://github.com/ramim94/atomic-steps
mkdir -p ~/.claude/skills
cp -r atomic-steps/skills/atomic-steps ~/.claude/skills/
```

### Claude apps (claude.ai, desktop)

Download [`dist/atomic-steps.zip`](https://github.com/ramim94/atomic-steps/raw/main/dist/atomic-steps.zip), then go to **Customize > Skills > + > Upload a skill** and upload it.

## Use it

After plan mode, say *"execute this with atomic-steps"* or *"one step at a time"*. You can also run it as a slash command: `/atomic-steps:atomic-steps` when installed as a plugin, or `/atomic-steps` when installed manually.

**Make it your default for every project** by adding this line to `~/.claude/CLAUDE.md`:

```
When I approve a plan, execute it with the atomic-steps skill.
```

### What you can say during a run

| Say | What happens |
|---|---|
| `commit` (or yes, looks good, ok) | Commits this step as its own commit |
| `discard` | Stashes the change (recoverable) and asks whether to retry, skip or revise the plan |
| `change <what>` | Applies the change and shows only the new diff |
| any question | Claude explains, pointing at exact file:line |
| `split` | Breaks the current step into smaller steps |
| `pause` | Stops where it is; resume later |
| `auto through step 5` | Runs and commits steps without stopping, one commit each, then gives one combined report. Stops if a check fails |
| `bigger steps` / `smaller steps` | Re-splits the remaining steps |

## How it uses git

- Asks you what to do with any uncommitted changes before it starts.
- Works on its own branch, `steps/<plan-slug>`.
- Makes one commit per approved step: `step 3/8: <title>`, with the reason in the commit body.
- Discard uses `git stash`, so nothing is lost. Run `git stash list` and `git stash pop` to get a discarded step back.
- Keeps the step list in `.claude/steps/<plan-slug>.md`, excluded from git through `.git/info/exclude`.
- Never pushes or merges without asking. At the end it offers to merge, squash-merge, open a PR or leave the branch.

## Works with Superpowers

**Superpowers is not required.** If you use [Superpowers](https://github.com/obra/superpowers), its `writing-plans` skill gives atomic-steps a good plan to start from. Its executors run every task without stopping, so add the CLAUDE.md line above to make sure atomic-steps handles execution.

## Status

v0.1.0 is an early release. Issues and PRs are welcome, especially reports of Claude skipping the stop between steps.

## License

[MIT](LICENSE)
