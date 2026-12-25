# Build notes

Every change that lands on `dev` adds a note file here, in the same commit or
PR: `Notes/<YYYY-MM-DD>-<short-slug>.md`. A build's notes are the files added
since the previous build, merged by `Scripts/build_notes.py`. Files are never
edited or removed after they land; they're the change log.

```
New:
- What changed, in user terms. Testers see it (What to Test).

Please test:
- What to try. Testers see it.

Internal:
- Tooling or code work users can't see. Kept in the build tag and here;
  testers never see it.
```

Every section is optional, but a file needs at least one line. Lines start
with `- ` (two spaces continue one). Keep them short and plain, run through the
humanizer skill, with no en or em dashes. Check a file with
`python3 Scripts/build_notes.py --check <file>`.
