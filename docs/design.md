# The design of the link checker

This document is authoritative. A change to what the tool does goes into this
document in the same pull request as the code.

## The need

Documents link to each other. When a person renames or deletes a file, the
links to that file stop working, and no message says so. The tool reads the
documents of one folder and says which links are broken, with the document and
the line.

## What the tool does

1. It reads every `.md` file in a folder and its subfolders, also in a hidden
   folder.
2. It finds each link and says its kind:
   - `file`: a path to a file or a folder, for example `guide.md` or
     `../guide.md#setup`;
   - `heading`: a heading in the same document, for example `#setup`;
   - `web`: a target that starts with a scheme or with `//`, for example
     `https://example.com`.
3. It checks each `file` and `heading` link and gives one result for each
   broken link: the document, the line, the target and the reason.

`Find-LcBrokenLink` does step 3 for `file` links: the reason is
`missing-file`, or `outside-folder` for a target outside the folder. The
check of `heading` links is not built yet (LC-HEADING-1).

## The rules

- **It only reads.** The tool changes no document. It writes a file only when
  the person names the file for the report.
- **It makes no network call.** It does not check a `web` link. A site can be
  down for a minute, and then a good link looks broken.
- **It never guesses.** When it cannot read a document, it stops with a
  message that names the document. It does not say that the links are good.
- **The same folder gives the same result.** The results are in the order of
  the document path, then of the line, then of the place in the line.
- **A path in a result uses forward slashes** on every system, and starts at
  the folder that the person gave.
- **A path is right when the file system finds it.** So `Guide.md` and
  `guide.md` are the same file on Windows and two files on Linux.

## How a target is read

- A target that starts with `/` starts at the folder that the person gave.
  Each other target starts at the folder of its document.
- A target that starts with `\` or with a drive, for example `\\host\share\a.md`
  or `C:/a.md`, is outside the folder. The tool does not ask the file system
  about it, so it makes no network call. The reason is `outside-folder`.
- The part after `#` is the heading. The part before it is the file.
- A link inside a fenced code block or inline code is an example. The tool does not
  read it.

## The parts

| Part | What it does |
|---|---|
| `ConvertFrom-LcMarkdown` | Reads the links in one text. It opens no file. |
| `Get-LcLink` | Lists the links of a folder. |
| `Get-LcDocument` | Lists the documents of a folder. Not built yet (LC-SUMMARY-1). |
| `Find-LcBrokenLink` | Gives the broken links of a folder. Today it checks `file` links only. |
| `tools/Test-Links.ps1` | The command that a person or a CI job runs. Not built yet (LC-COMMAND-1). |

## What the tool does not read yet

- Reference links, such as `[text][name]` (LC-REFERENCE-LINKS-1).
- A target with an encoded character, such as `my%20guide.md`
  (LC-ENCODED-TARGET-1).
- A target that has parentheses in it.
- Link text with more than one pair of brackets inside each other.
- A link that is written over two lines (LC-TWO-LINE-LINKS-1).
- HTML links, such as `<a href="guide.md">`.
- A link after a code block in a list item, when that block has no closing
  fence (LC-EXAMPLE-LINKS-1).
- A link after a code fence that is indented by a tab and is not in a list
  (LC-EXAMPLE-LINKS-1).

It reads these, and they are not links (LC-EXAMPLE-LINKS-1):

- A link in a code block that has no fence and is indented by four spaces.
- A link in an HTML comment.
- A link in a code block of a list item, when a line of that item before it starts
  at the left edge, or when the block is in a quote on the line of the item.
