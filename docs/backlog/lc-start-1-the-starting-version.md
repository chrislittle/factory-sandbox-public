# LC-START-1: the starting version lists the links in a folder of documents

**DONE 2026-12-30.** PR: feat/lc-start-1-the-starting-version.

> **Open board** | Closed since this list was last checked | 1 | **LC-START-1** | 2026-12-30. **The tool lists the links in a folder of documents.** |

## What was needed

A small practice project with a design, tests, a CI and a backlog.

## Done (2026-12-30)

- `docs/design.md`: what the tool does and what it does not do.
- `Get-LcLink` lists each link with its document, line, target and kind. It
  uses `ConvertFrom-LcMarkdown`, which reads one text.
- Tests: `tests/unit/Get-LcLink.Tests.ps1`, the ledger gate, the test of the
  runner, and the test of the `CI result` job. 38 mutations applied, 38 caught.
- Found on the way: the first reader read some links two times and closed a code
  block too early. Both are corrected, with tests.
- Left out: each other item in this folder. Reference links are
  LC-REFERENCE-LINKS-1 and encoded characters are LC-ENCODED-TARGET-1.
