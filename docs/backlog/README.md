# The work item ledger

**One file per work item.** The directory listing is the list.

## Why

When every work item is appended to one file, at one anchor near the top, two
open pull requests collide on the same lines every time, in a file whose
content has nothing to do with either change. Two files that are never the
same file cannot conflict, so that is the rule here.

There is **no generated index**, on purpose. An index is one more file that
every pull request would edit, which is the problem this avoids.

## The file

A work item is a file here, named after the item in lower case, then a short
slug:

```
docs/backlog/lc-heading-1-links-to-headings.md
```

It starts with the item and its state:

```markdown
# LC-HEADING-1: a link to a heading that is not there is found

**OPEN.** Filed 2026-12-30 by LC-START-1. Kind: code.
```

The ID starts with `LC-`, is upper case letters, digits and dashes, and ends
in a number. The state is one of `**OPEN.**`, `**DONE <date>.**`,
`**PARKED.**` or `**DECIDED.**`. Every OPEN item has a `## What it must prove`
section: the tests that show the work is done.

## The lines the factory reads

Each item that is not DONE also has these two lines. Without them, the factory
does not know which worker can build the item, and the job waits for the owner.

- The files or folders that the item changes, as plain paths from the root of
  the repository, with no pattern and no space:
  `> **Paths** | src/LinkCheck/Public/Get-LcLink.ps1, tests/unit/Get-LcLink.Tests.ps1 |`
- What the job needs beyond a cloud builder. Here it is always `none`:
  `> **Needs** | none |`

## The open board is SHOWN, not stored

The board is built from the items and printed when somebody asks for it. A row
lives with the item it describes, as one line anywhere in its file:

```
> **Open board** | Open work | 10 | **LC-HEADING-1** | **The tool does not check links to headings** |
```

The fields are the section, the order within it (a whole number), the label
(the item's own ID, in bold), and the text of the row. The sections, in the
order the board prints them:

- `Waiting on the owner`
- `Open work`
- `Assessed and recorded, not wanted yet`
- `Closed since this list was last checked`

Then:

```
./tools/Update-LcBoard.ps1
```

The board is printed, never committed: a committed board is a shared file that
every pull request edits. A line inside a fenced code block, like the ones on
this page, is an example and not a row.

`tests/unit/Ledger.Tests.ps1` fails when an item file does not name itself and
its state, when a board line is malformed or names a section the board does not
know, when two rows share a label, when an OPEN or PARKED item is not on the
board, when a DONE item still sits in an open section, when an OPEN item does
not say what it must prove, or when an OPEN or PARKED item has no Paths line or
no Needs line.

## Closing an item

In the same pull request that does the work:

- Change the status line to `**DONE <date>.** PR: <branch>.`
- Move the board line to `Closed since this list was last checked`, with order
  1, the date and one bold sentence of what changed:

  ```
  > **Open board** | Closed since this list was last checked | 1 | **LC-HEADING-1** | 2026-12-01. **a link to a heading that is not there is found.** |
  ```

- Append a section whose heading is exactly `## Done (<date>)`: what was built,
  the tests, what was found on the way, and each new item filed for what was
  left out.

A gap left unfixed is its own new item file, with its board line, in the same
pull request. A "Left" note alone is not tracked.
