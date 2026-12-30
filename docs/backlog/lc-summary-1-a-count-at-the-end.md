# LC-SUMMARY-1: the command prints a count at the end

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-COMMAND-1.

> **Open board** | Open work | 30 | **LC-SUMMARY-1** | **The command does not say how much it checked** |

> **Paths** | tools/Test-Links.ps1, tests/unit/Test-Links.Tests.ps1, src/LinkCheck/Public/Get-LcDocument.ps1, src/LinkCheck/Public/Get-LcLink.ps1, src/LinkCheck/LinkCheck.psd1, tests/unit/Get-LcDocument.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

With no broken link, the command prints nothing. A person cannot see the
difference between "all links are good" and "it read no document".

## The change

The last line that the command prints is a count:

```
Checked 14 links in 3 documents. 2 are broken.
```

The count of links has the links of the kind `file`, which are the ones that the
tool checks today. When the folder has no document, the line is
`Found no documents.` and the exit code is 2, because nothing was checked.

`Get-LcLink` gives nothing for a document with no link, so its result cannot
give the count of documents. A new exported function `Get-LcDocument -Path
<folder>` gives the path of each document. `Get-LcLink` uses it, so one place
decides what a document is.

## What it must prove

- Three documents with 14 links that are checked, and 2 broken, print exactly
  the line above.
- One good link in one document prints
  `Checked 1 link in 1 document. 0 are broken.`
- One broken link in one document prints
  `Checked 1 link in 1 document. 1 is broken.`
- A document with no link counts as a document.
- A `web` link or a `heading` link does not change the count.
- Each existing test of `Get-LcLink` gives the same result as today.
- A folder with no document prints `Found no documents.` and exits with 2.
