# LC-HEADING-1: a link to a heading that is not there is found

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-MISSING-FILE-1.

> **Open board** | Open work | 40 | **LC-HEADING-1** | **The tool does not check links to headings** |

> **Paths** | src/LinkCheck/Private, src/LinkCheck/Public/Find-LcBrokenLink.ps1, tests/unit/Find-LcBrokenLink.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

`setup.md#step-2` opens the right file at the wrong place when the heading
"Step 2" has a new name.

## The change

`Find-LcBrokenLink` also checks the part after `#`, for a link of the kind
`heading` and for a link to another `.md` file. The reason is
`missing-heading`. The name of a heading is its text in lower case, with no
punctuation, and with a dash for each space. The second heading with the same
name gets `-1`, the third gets `-2`. A line in a code block is not a heading.

## What it must prove

- `[x](#step-2)` is good with the heading `## Step 2` and broken without it.
- `[x](setup.md#step-2)` reads the headings of `setup.md`.
- The heading `## What's new?` has the name `whats-new`.
- Two headings `## Notes` make `#notes` and `#notes-1` good, and `#notes-2`
  broken.
- `# not a heading` in a code block makes no heading.
- A link to a missing file gives `missing-file` one time, and no
  `missing-heading`.
