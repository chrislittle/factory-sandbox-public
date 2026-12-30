# LC-MISSING-FILE-1: Find-LcBrokenLink finds each link to a file that does not exist

**DONE 2026-12-30.** PR: factory/job-11. Filed 2026-12-30 by LC-START-1. Kind: code.

> **Open board** | Closed since this list was last checked | 10 | **LC-MISSING-FILE-1** | **The tool lists links and does not say which ones are broken** |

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

## Done (2026-12-30)

- Added the exported function `Find-LcBrokenLink` in
  `src/LinkCheck/Public/Find-LcBrokenLink.ps1` and listed it in
  `LinkCheck.psd1`. It calls `Get-LcLink`, checks each `file` link with the
  file system, and gives `File`, `Line`, `Target` and `Reason` `missing-file`.
- Tests: `tests/unit/Find-LcBrokenLink.Tests.ps1`, 14 tests, one or more for
  each line of What it must prove, and also for the order of the line and for
  `/b.md` that exists only beside the document.
- Mutations, each caught by a failed test: no removal of the part after `#`;
  no `/` start at the folder of `-Path`; no skip of `heading` and `web`
  links; folders not accepted; the target in the result without its `#` part.
- `docs/design.md` and `README.md` now say that the tool finds links to
  missing files. The check of `heading` links stays with LC-HEADING-1.
- Round 2, from the review of round 1: on Windows, a target such as
  `\\host\share\a.md` made a network call, and `C:/x.md` or `\x.md` was read
  from outside the folder, because `Path.Combine` keeps a rooted second path.
  Now a target that starts with `\` or a drive, also after a leading `/`, gets
  the reason `outside-folder`, and the file system is not asked. Seven new
  tests: six targets, each with a mock that proves no `Test-Path` call on a
  link, and `docs/b.md` still read from the folder of the document. 21 tests
  in the file.
- Mutations of round 2, each caught: no check for a leading `\` (3 tests
  fail); no check for a drive (3 tests fail); no `continue` after the
  `outside-folder` result (6 tests fail). A third check,
  `[System.IO.Path]::IsPathRooted`, was removed: no test failed without it,
  because the two other checks cover every rooted target after the `/` is
  removed.
- `docs/design.md` (How a target is read) now says which targets are outside
  the folder. CI runs on Linux only, so the Windows network call itself is
  not measured; the tests prove that the file system is not asked.
