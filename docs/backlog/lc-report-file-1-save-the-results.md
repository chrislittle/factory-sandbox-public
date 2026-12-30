# LC-REPORT-FILE-1: the command saves the results to a file

**PARKED.** Filed 2026-12-30 by LC-START-1. Kind: code. It waits for LC-COMMAND-1.

> **Open board** | Open work | 60 | **LC-REPORT-FILE-1** | **The results are only on the screen** |

> **Paths** | tools/Test-Links.ps1, tests/unit/Test-Links.Tests.ps1, docs/design.md, README.md |
> **Needs** | none |

## What is needed

A person wants to keep the list of broken links and open it in a spreadsheet.

## The change

A new optional parameter `-ReportPath <file>` on `tools/Test-Links.ps1`. The
file is CSV with the columns `File`, `Line`, `Target` and `Reason`. With no
broken link, the file has only the line of column names. The exit codes do not
change.

## What it must prove

- Two broken links give a file that `Import-Csv` reads as two rows with the
  right values.
- A target with a comma comes back from `Import-Csv` unchanged.
- No broken link gives a file with the column names and no row.
- With no `-ReportPath`, the command writes no file.
- A report path in a folder that does not exist exits with 2.
