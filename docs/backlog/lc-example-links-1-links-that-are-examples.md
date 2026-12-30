# LC-EXAMPLE-LINKS-1: the tool reads no link in a comment or in a code block with no fence

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-MISSING-FILE-1.

> **Open board** | Open work | 90 | **LC-EXAMPLE-LINKS-1** | **An example link in a comment or an indented code block shows as broken** |

> **Paths** | src/LinkCheck/Private/ConvertFrom-LcMarkdown.ps1, tests/unit/Get-LcLink.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

The tool reads some links that a reader of the document never sees as links.
It also loses the links after a code block in a list item, when that block has
no closing fence.

## The change

`ConvertFrom-LcMarkdown` reads no link in an HTML comment, also when the comment
has more than one line. It reads no link in a code block that is indented by
four spaces: a line outside a list, after an empty line or another line of the
same block. A code block in a list item ends at the first line with text that
is indented less than the text of that item.

## What it must prove

- `<!-- [x](no.md) --> [y](yes.md)` gives only `yes.md`.
- A comment over three lines gives no link, and a link after it is read.
- An empty line and then `    [x](no.md)` gives no link.
- `    [x](yes.md)` under a list item gives `yes.md`.
- A code block in a list item with no closing fence, and then a paragraph with
  `[y](yes.md)`, gives `yes.md`.
- A fence indented by a tab after a paragraph starts no code block, so a link
  after it is read.
- `- an item`, `wrapped text`, and then a code block indented by four spaces give
  no link from that block.
- A code block that starts in a quote on the line of a list item gives no link.
- Each existing test gives the same result as today.
