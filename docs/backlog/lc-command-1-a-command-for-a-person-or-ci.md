# LC-COMMAND-1: a command prints the broken links and fails when there is one

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-MISSING-FILE-1.

> **Open board** | Open work | 20 | **LC-COMMAND-1** | **A person or a CI job has no command to run** |

> **Paths** | tools/Test-Links.ps1, tests/unit/Test-Links.Tests.ps1, docs/design.md, README.md |
> **Needs** | none |

## What is needed

A person wants one command and lines to read. A CI job wants an exit code.

## The change

A new script `tools/Test-Links.ps1 -Path <folder>`. It prints one line for each
broken link:

```
setup.md, line 12: links to install.md, but that file does not exist.
```

The exit code is 0 with no broken link, 1 with one or more, and 2 when the
check could not run.

## What it must prove

- One broken link prints exactly the line above and exits with 1.
- No broken link prints no such line and exits with 0.
- A folder that does not exist exits with 2 and prints a message that names it.
