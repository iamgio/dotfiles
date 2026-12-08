---
name: code-comments
description: >
  Audit and clean up the code comments added by a change. Classifies each
  comment as a tautology, stale, an excuse, or a decision record; deletes
  tautologies and stale comments, deletes excuses and files an issue to fix the
  hacky code they justify, and keeps decision records. Use when asked to clean
  up, audit, or triage comments on a diff, branch, or commit.
---

# Clean up the comments a change added

Comments written during implementation tend to accumulate noise: narration of
the code, references to how things used to work, and justifications that let a
shortcut slip through review. This skill removes that noise and turns the
justified shortcuts into tracked work.

## Scope

1. Determine the change under review: the commit, branch, or working-tree diff
   the user names. Without one, use the current branch against its base, plus
   uncommitted changes.
2. Collect every comment **added** by that change: inline comments and doc
   comments (KDoc, Javadoc, docstrings, JSDoc, and so on). Extract them from the
   diff (`git diff -U0 <base>`), not from whole files.
3. Leave pre-existing comments alone, even when the diff shows them as added
   because they were moved or re-indented. Compare against the base to tell.

## Categories

Classify each comment as exactly one of:

- **Tautology**: repeats what the code already says (narrates the next line,
  restates a name or signature, or repeats the doc comment above it).
- **Stale**: refers to code or implementation details that no longer apply,
  including contrasts with a previous approach ("no longer copies", "instead of
  the old X", "where Y used to"), or claims the code does not hold
  ("the only place that does Z" when another place does).
- **Excuse**: justifies a hacky or fragile implementation so it can stand,
  typically by leaning on an implicit invariant ("this works because the input
  is always contiguous", "safe since only called from X"). These get copied
  into new code along with the hack.
- **Decision record**: documents an important, non-obvious decision: an
  invariant, a performance trade-off, an ordering constraint, or why a simpler
  alternative is wrong.

When a comment mixes kinds, split it: keep the decision-record part and remove
the rest.

## Actions

| Category        | Action                                                          |
|-----------------|-----------------------------------------------------------------|
| Tautology       | Delete                                                          |
| Stale           | Delete, or rewrite only the stale part out of a doc comment     |
| Excuse          | Delete, and file an issue to fix the implementation it excuses  |
| Decision record | Keep                                                            |

- **Required documentation**: when project rules require doc comments on every
  public declaration, do not delete a tautological doc comment outright. Cut it
  down to the contract (inputs, outputs, guarantees) instead.
- **Restoring originals**: if the change edited a pre-existing comment only to
  add stale or tautological wording, revert it to the original text.
- **Excuses and issues**:
  - Read the code the excuse covers first, so the issue states the concrete
    fragility: what invariant it depends on, what breaks if it stops holding,
    and where.
  - Group excuses that justify the same hack into one issue, and mention known
    related problems in it.
  - Propose a fix direction, without implementing it unless asked.
  - Use the repository's issue tracker (`gh issue create`), with no assistant
    attribution. If the tracker is unavailable, list the issue drafts in the
    report instead.
- Do not change behavior. This is a comment-only pass; implementation defects
  found along the way go into issues or the report.

## Verify

Run the project's formatter or linter and the tests of the touched modules.
Comment edits can break lint rules (for example, a misplaced doc comment) and
doctests.

## Report

End with a table of every comment examined: location, short quote, category,
and action taken, including the decision records kept. Then list the issues
filed with their links, and any comments deliberately left alone (such as
pre-existing ones) with the reason.
