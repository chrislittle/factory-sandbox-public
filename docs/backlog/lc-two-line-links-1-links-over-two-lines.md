# LC-TWO-LINE-LINKS-1: the tool reads a link that is written over two lines

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-MISSING-FILE-1.

> **Open board** | Open work | 65 | **LC-TWO-LINE-LINKS-1** | **A broken link that is written over two lines is not found** |

> **Paths** | src/LinkCheck/Private/ConvertFrom-LcMarkdown.ps1, tests/unit/Get-LcLink.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

Many documents break a long line inside the text of a link. The tool reads one
line at a time, so it does not see that link.

## The change

`ConvertFrom-LcMarkdown` also reads a link when a line break is in its text or
between its target and its title. `Line` is the line where the link starts. A
link does not go over an empty line.

## What it must prove

- `[the long` on line 3 and `guide](guide.md)` on line 4 give one link with
  line 3 and the target `guide.md`.
- `[x](guide.md` and then `"The guide")` give the target `guide.md`.
- `[the long`, an empty line, and `guide](guide.md)` give no link.
- The same two lines in a code block give no link.
- The two lines in a quote, each with `> ` at its start, give one link.
- Each existing test gives the same result as today.
