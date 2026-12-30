# LC-MISSING-FILE-1: Find-LcBrokenLink finds each link to a file that does not exist

**OPEN.** Filed 2026-12-30 by LC-START-1. Kind: code.

> **Open board** | Open work | 10 | **LC-MISSING-FILE-1** | **The tool lists links and does not say which ones are broken** |

> **Paths** | src/LinkCheck/Public/Find-LcBrokenLink.ps1, src/LinkCheck/LinkCheck.psd1, tests/unit/Find-LcBrokenLink.Tests.ps1, docs/design.md, README.md |
> **Needs** | none |

## What is needed

The tool must say which links go to a file that is not there. Today it only
lists the links.

## The change

A new exported function `Find-LcBrokenLink -Path <folder>`. It calls
`Get-LcLink` and checks each link of the kind `file`. For each broken link it
gives one object with `File`, `Line`, `Target` and `Reason`. The reason is
`missing-file`.

- The part of the target after `#` is not part of the path.
- A target that starts with `/` starts at the folder of `-Path`. Each other
  target starts at the folder of its document (`docs/design.md`, How a target
  is read).
- A link to a folder that exists is not broken.
- It gives nothing for a link of the kind `heading` or `web`.

## What it must prove

- In `setup.md`, `[x](install.md)` with no `install.md` gives one result:
  `File` is `setup.md`, `Line` is the line of the link, `Target` is
  `install.md`, `Reason` is `missing-file`.
- With `install.md` in the folder, the result is empty.
- `[x](install.md#step-2)` is not broken when `install.md` exists, and is
  broken when it does not.
- In `docs/a.md`, `[x](../b.md)` finds `b.md` in the folder above, and
  `[x](b.md)` does not.
- In `docs/a.md`, `[x](/b.md)` finds `b.md` in the folder of `-Path`.
- `[x](docs)` is not broken when the folder `docs` exists.
- `[x](#setup)` and `[x](https://example.com)` give no result.
- Two broken links in two documents give two results in the order of the path.
- A folder that does not exist throws.
