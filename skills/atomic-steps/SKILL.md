---
name: "atomic-steps"
description: "Use when implementing an approved plan (plan mode, a plan file, or a multi-step feature) and the user wants to go one small change at a time, reviewing and deciding on each change before the next. Triggers: one step at a time, walk me through it, /atomic-steps."
---

# Atomic Steps

Turn a big plan into small steps the user can actually understand, then implement them one at a time. After each step: show the change, explain it, answer questions, and wait for the user to commit or discard it.

**Core rule:** One step, then stop. The user's explicit decision on step N is the only thing that starts step N+1.

While this skill is active it overrides any "continuous execution" or "don't check in between tasks" guidance from other plan-execution skills.

## 0. Set up (once per plan)

1. Confirm the project is a git repo. If not, offer `git init` + an initial commit. Don't continue without git: discard depends on it.
2. If the working tree is dirty, show `git status --short` and ask: commit it, stash it, or stop. Never build on top of the user's uncommitted changes.
3. Create a branch: `git switch -c steps/<plan-slug>`.
4. Add `.claude/steps/` to `.git/info/exclude` so the step list never lands in a step commit or a stash.

## 1. Break the plan into atomic steps

Read the plan (the plan-mode plan, a file the user names, or the request itself). Rewrite it as steps where each step:
- does ONE thing that can be explained in one sentence
- touches about 1-3 files and roughly 150 changed lines or fewer (split anything bigger)
- leaves the project building and running
- has a concrete check: a test, a command, or "open X and you'll see Y"

Order: foundations first (types, schema, config), then logic, then wiring/UI, then cleanup.

Save to `.claude/steps/<plan-slug>.md`, one block per step:

```
## Step 3/8: Add retry helper for API calls  [pending]
Why: failed requests currently crash the sync job
Files: src/api/retry.ts (new), src/api/client.ts
Check: npm test -- retry
New concepts: exponential backoff
```

Show the user ONLY a compact table (#, title, files, ~lines), not the whole plan. Ask: "Go, or reorder / split / merge any steps?" Wait for the answer.

## 2. The step loop

**a. Implement** only what this step says. If you find you need a file not listed for the step, say so in the report instead of silently widening scope. Run the step's check.

**b. Report** in exactly this shape:

```
### Step 3/8: Add retry helper  (+42 -3, 2 files)

What changed
- 2-4 plain-English bullets about behavior, not syntax

Why this way
- the key decision, and the alternative you did not take

The diff
<git diff for this step, grouped by file. Over ~80 lines: show the important hunks with file:line and summarize the rest>

Worth a look
- risky lines, assumptions, edge cases
- any new concept or API explained in 1-2 sentences

Check: PASS 12 tests  (or FAIL + the relevant output)

Next: commit | discard | change <what> | ask anything | split | pause
```

**c. Stop.** End your turn and wait for the user.

**d. Discuss.** Answer questions by pointing at exact file:line. If the user asks for changes, make them, then show only the new diff since the last report and offer the options again. Repeat as long as the user wants.

**e. Act on the decision:**

| User says | Do |
|---|---|
| commit / yes / looks good / ok / ship it | `git add <step files>`, then `git commit -m "step 3/8: Add retry helper" -m "<why>"`; mark the step `[committed <sha>]` |
| discard / no / undo | `git stash push -u -m "discarded step 3: Add retry helper"` (recoverable with `git stash list`); mark `[discarded]`; ask: retry a different way, skip, or revise the plan |
| change ... | edit, then report only the incremental diff |
| split | stash the current change, rewrite the step as 3a/3b in the steps file, show the mini-list, start 3a |
| pause | leave the tree as is, note where you stopped in the steps file, stop |
| a question, "hmm", anything unclear | treat it as discussion, not approval |

**f. Re-check the plan.** After each commit or discard, if what you learned changes later steps, update the steps file and show what changed before starting the next step.

## 3. Finish

Show a table of all steps with their status, plus `git log --oneline <base>..HEAD`. Offer: merge, squash-merge, open a PR, or leave the branch. Never push or merge without asking.

## Speed controls (only the user grants these)

- "auto through step 5": implement and commit each step as its own commit without stopping, then give one combined report. Stop at once if a check fails. The grant ends at the step named.
- "bigger steps" / "smaller steps": re-split the remaining steps and show the new table.

## Red flags: stop if you think

| Thought | Reality |
|---|---|
| "This step and the next are tiny, I'll do both" | One step per stop. Tiny steps are fast to approve. |
| "They approved the last step, that covers this one" | Approval is per step. |
| "I'll commit now, they can revert later" | Never commit without the user's decision. |
| "The check failed but it's unrelated" | Report it under Check; the user decides. |
| "The diff is long, a summary is enough" | Show the important hunks with file:line. Seeing the code is the point. |
| "I'll fix that other file while I'm here" | Out of scope. Mention it and propose a new step. |