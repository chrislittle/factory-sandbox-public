# Link checker

A small PowerShell 7 tool that finds broken links in a folder of Markdown
documents. This repository is the practice project of a software factory: the
factory builds the open items of the backlog one at a time.

Today the tool lists the links. The first backlog item makes it find the
links that go to a missing file.

```powershell
Import-Module ./src/LinkCheck/LinkCheck.psd1
Get-LcLink -Path ./docs
```

## What is here

| Path | What it is |
|---|---|
| `docs/design.md` | What the tool does and what it does not do. |
| `docs/backlog/` | The work items, one file per item. `docs/backlog/README.md` holds the format. |
| `src/LinkCheck/` | The `LinkCheck` module. One function per file in `Public/` and `Private/`. |
| `tests/unit/` | Pester 5 tests. |
| `tools/Invoke-LcTests.ps1` | The one way to run the checks. It pins Pester 5.9.1 and PSScriptAnalyzer 1.25.0. |
| `tools/Update-LcBoard.ps1` | Prints the open board, built from the work items. It writes no file. |
| `.github/workflows/ci.yml` | CI on GitHub-hosted runners: `Pester tests`, `Lint`, then `CI result`. |

## Run the checks

```powershell
./tools/Invoke-LcTests.ps1
./tools/Invoke-LcTests.ps1 -TestsOnly -TestPath tests/unit/Get-LcLink.Tests.ps1
./tools/Update-LcBoard.ps1
```

A pull request is green only when `CI result` passed on its head commit.
