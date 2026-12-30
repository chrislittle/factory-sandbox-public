# LC-EXCLUDE-1: a person can name folders that the tool skips

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-MISSING-FILE-1.

> **Open board** | Open work | 50 | **LC-EXCLUDE-1** | **The tool reads every folder, also the ones a person does not want** |

> **Paths** | src/LinkCheck/Public/Get-LcLink.ps1, src/LinkCheck/Public/Find-LcBrokenLink.ps1, tests/unit/Get-LcLink.Tests.ps1, tests/unit/Find-LcBrokenLink.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

A folder such as `node_modules` holds documents from other people. Their broken
links hide the ones that matter.

## The change

A new optional parameter `-Exclude <string[]>` on `Get-LcLink` and
`Find-LcBrokenLink`. Each value is a folder path from `-Path`, with forward
slashes. The tool reads no document in that folder or its subfolders. A link
from another document to a file in that folder is still checked.

## What it must prove

- `-Exclude old` skips `old/a.md` and `old/more/b.md`, and reads `older/c.md`.
- `-Exclude docs/old` skips `docs/old/a.md` and reads `old/b.md`.
- A link from `a.md` to `old/a.md` is not broken with `-Exclude old`.
- With no `-Exclude`, each existing test gives the same result as today.
- An excluded folder that does not exist throws and names the folder.
