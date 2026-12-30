# LC-ENCODED-TARGET-1: a target with an encoded character finds its file

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-MISSING-FILE-1.

> **Open board** | Open work | 80 | **LC-ENCODED-TARGET-1** | **A good link to a file with a space in its name shows as broken** |

> **Paths** | src/LinkCheck/Public/Find-LcBrokenLink.ps1, tests/unit/Find-LcBrokenLink.Tests.ps1, docs/design.md |
> **Needs** | none |

## What is needed

A link to `my guide.md` is often written as `my%20guide.md`. The file exists,
and the tool must not say that it is missing.

## The change

`Find-LcBrokenLink` decodes the path of the target before it looks for the
file. `Target` in the result keeps the text of the document.

## What it must prove

- `[x](my%20guide.md)` is not broken when `my guide.md` exists.
- `[x](my%20guide.md)` with no such file gives the target `my%20guide.md`.
- `[x](a%23b.md)` finds the file `a#b.md`.
- `[x](100%.md)` finds the file `100%.md`.
