# LC-REFERENCE-LINKS-1: the tool reads links that use a name

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-MISSING-FILE-1.

> **Open board** | Open work | 70 | **LC-REFERENCE-LINKS-1** | **A link such as [text][name] is not read, so a broken one is not found** |

> **Paths** | src/LinkCheck/Private/ConvertFrom-LcMarkdown.ps1, tests/unit/Get-LcLink.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

Markdown has a second form of link. The text has `[the guide][guide]`, and
another line has `[guide]: guide.md`.

## The change

`ConvertFrom-LcMarkdown` also reads each line of the form `[name]: target`. It
gives one link with the line number of that line. A line in a code block is
not read. A name that starts with `^` is a footnote and is not read. The tool does not check that a name in the text has such a line.

## What it must prove

- `[guide]: guide.md` on line 5 gives one link with line 5 and the target
  `guide.md`.
- `[guide]: guide.md "The guide"` gives the target `guide.md`.
- `[guide]: https://example.com` has the kind `web`.
- The same line in a code block gives no link.
- `[^1]: word` gives no link.
- Each existing test gives the same result as today.
