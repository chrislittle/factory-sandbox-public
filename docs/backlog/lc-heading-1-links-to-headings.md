# LC-HEADING-1: a link to a heading that is not there is found

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-SUMMARY-1.

> **Open board** | Open work | 40 | **LC-HEADING-1** | **The tool does not check links to headings** |

> **Paths** | src/LinkCheck/Private, src/LinkCheck/Public/Find-LcBrokenLink.ps1, tests/unit/Find-LcBrokenLink.Tests.ps1, tools/Test-Links.ps1, tests/unit/Test-Links.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

`setup.md#step-2` opens the right file at the wrong place when the heading
"Step 2" has a new name.

## The change

`Find-LcBrokenLink` also checks the part after `#`, for a link of the kind
`heading` and for a link to another `.md` file. The reason is
`missing-heading`. The name of a heading is its text in lower case, with a dash
for each space, and with no other punctuation than `-` and `_`. The second
heading with the same name gets `-1`, the third gets `-2`. A line in a code
block is not a heading.

`tools/Test-Links.ps1` prints this line for a `missing-heading`:

```
setup.md, line 12: links to install.md#step-2, but that heading does not exist.
```

The count of LC-SUMMARY-1 now also has the links of the kind `heading`.

## What it must prove

- `[x](#step-2)` is good with the heading `## Step 2` and broken without it.
- `[x](setup.md#step-2)` reads the headings of `setup.md`.
- The heading `## What's new?` has the name `whats-new`.
- The heading `## Step-2 of my_tool` has the name `step-2-of-my_tool`.
- Two headings `## Notes` make `#notes` and `#notes-1` good, and `#notes-2`
  broken.
- `# not a heading` in a code block makes no heading.
- The command prints exactly the line above for a missing heading, and still
  prints the line of LC-COMMAND-1 for a missing file.
- One link of the kind `heading` makes the count of the command one higher.
- A link to a missing file gives `missing-file` one time, and no
  `missing-heading`.
