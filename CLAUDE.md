# Link checker - the brief for every worker

A small PowerShell tool that finds broken links in a folder of Markdown
documents. Every person or agent that changes it follows these rules.
**Read `docs/design.md` first. It is authoritative.**

## Every change

1. **One work item per pull request.** Each item is one file in
   `docs/backlog/` (the format is in `docs/backlog/README.md`). The pull
   request title and each commit subject start with the item ID.
2. **Tests first.** Write the Pester test from the item's "What it must prove"
   before the code. Show that the new test fails for the right reason. A pull
   request with no test for its change fails review.
3. **Run the checks with `./tools/Invoke-LcTests.ps1`,** never a bare
   `Invoke-Pester`. One file: `-TestsOnly -TestPath tests/unit/<File>.Tests.ps1`.
   Run the full suite once before you push.
4. **Keep the documents right.** When a change makes a sentence of
   `docs/design.md` or `README.md` wrong, correct it in the same pull request.
5. **Close the item in the same pull request:** change its state line to
   `**DONE <date>.** PR: <branch>.`, move its board line to
   `Closed since this list was last checked`, and add a `## Done (<date>)`
   section. A gap you leave is its own new item file, with the state PARKED.
6. **Do not change the state of another item.** The owner opens the next item.
7. **No real identifiers.** Never write a person's name or email, an
   organization, a tenant, a subscription id or a GitHub user handle into a
   file. Use `example.com`, `contoso` and `<placeholder>`.
8. **Never merge.** A builder and a reviewer never merge a pull request.

## The code

- PowerShell 7.2 or later. Module `LinkCheck`; every function noun starts with
  `Lc` (`Get-LcLink`). One function per file: exported ones in
  `src/LinkCheck/Public/` and listed in `FunctionsToExport` in
  `src/LinkCheck/LinkCheck.psd1`; helpers in `src/LinkCheck/Private/`.
- No network call. No file write, except a report file that the person names.
- Never assign `$home`, `$host`, `$pid`, `$args` or `$input`. Never name a
  variable `$p` in a script that calls `Invoke-Pester`.

## CI

`.github/workflows/ci.yml` runs `Pester tests` and `Lint`, then `CI result`.
`CI result` passes only when every other job passed. A pull request is green
only when `CI result` passed on its head commit. Pin every action by its full
commit SHA, with the version as a comment.
