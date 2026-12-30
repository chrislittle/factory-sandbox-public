# LC-SUMMARY-1: the command prints a count at the end

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-COMMAND-1.

> **Open board** | Open work | 30 | **LC-SUMMARY-1** | **The command does not say how much it checked** |

> **Paths** | tools/Test-Links.ps1, tests/unit/Test-Links.Tests.ps1 |
> **Needs** | none |

## What is needed

With no broken link, the command prints nothing. A person cannot see the
difference between "all links are good" and "it read no document".

## The change

The last line that the command prints is a count:

```
Checked 14 links in 3 documents. 2 are broken.
```

The count of links has the kinds that the tool checks, and not `web`. When the
folder has no document, the line is `Found no documents.` and the exit code is 2,
because nothing was checked.

## What it must prove

- Three documents with 14 links that are checked, and 2 broken, print exactly
  the line above.
- One link in one document prints `Checked 1 link in 1 document. 0 are broken.`
- A `web` link does not change the count.
- A folder with no document prints `Found no documents.` and exits with 2.
