# LC-EXCLUDE-1: a person can name folders that the tool skips

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-SUMMARY-1.

> **Open board** | Open work | 50 | **LC-EXCLUDE-1** | **The tool reads every folder, also the ones a person does not want** |

> **Paths** | src/LinkCheck/Public, tools/Test-Links.ps1, tests/unit, docs/design.md, README.md |
> **Needs** | none |

## What is needed

A folder such as `node_modules` holds documents from other people. Their broken
links hide the ones that matter.

## The change

A new optional parameter `-Exclude <string[]>` on `Get-LcDocument`,
`Get-LcLink`, `Find-LcBrokenLink` and `tools/Test-Links.ps1`. Each value is a folder path from `-Path`, with forward
slashes. The tool reads no document in that folder or its subfolders. A link
from another document to a file in that folder is still checked.

## What it must prove

- `-Exclude old` skips `old/a.md` and `old/more/b.md`, and reads `older/c.md`.
- `-Exclude docs/old` skips `docs/old/a.md` and reads `old/b.md`.
- A link from `a.md` to `old/a.md` is not broken with `-Exclude old`.
- With no `-Exclude`, each existing test gives the same result as today.
- An excluded folder that does not exist throws and names the folder. The
  command exits with 2.
- `tools/Test-Links.ps1 -Exclude old` prints no broken link of `old/a.md`, and
  its count does not have that document.
