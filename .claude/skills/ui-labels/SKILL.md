---
name: ui-labels
description: How to word anything a user sees in Metrix (button and row titles, toggle labels, section headers, footers and helper text, subtitles, picker options, icons). Use before adding or changing any user-visible string in App/, and when reviewing the app's wording.
---

# Labels in Metrix

Copied from Snowdoku, where the user worked these rules out by editing the app's text. The examples from there are kept because they show the taste.

Above all, assume nobody will read your words. People scan, and most never read a footer. So fewer words are better than more, and a single word is best whenever one will do. Every label has to work for someone who only glances at it.

This is for UI text. Prose (build notes, App Store text) follows the humanizer skill instead.

## Rules

1. **Fewer words. One if you can.** "Import a Puzzle" → "Import". "Today's puzzle" → "Daily". If a word can go without losing the meaning, it goes.
2. **Name the feature; don't describe it.** A label is a proper name, not a sentence about what happens. "Remove notes when placing a digit" → "Auto-update notes". A name is short and something people can talk about. The helper text explains it, if anything does.
3. **Let the screen supply the context.** Don't repeat what the section, page or app already says. Under Lessons, "1 of 37 chapters done" is just "1 of 37".
4. **Numbers and choices go in the control, not the label.** "When 15 or fewer cells remain" plus a stepper → "Remaining cells" plus a picker showing 15.
5. **Helper text: one short line that starts with a strong verb and says what happens.** "Prevent changing a digit after entry." "Redoes undo." Don't tell people what to do, and don't restate the label.
6. **No helper text is fine.** Most settings don't need one. Drop a subtitle or footer that only repeats the label, lists a range or adds a caveat.
7. **Show it instead.** When a behavior really needs explaining, draw it. A picture gets looked at; a paragraph doesn't get read.
8. **Explain only what's picked.** A picker's footer describes the current choice, never every option. Off often needs nothing.
9. **Use the words the Metrix server uses.** Sessions, events, flags, members, app key. Don't paraphrase them, or the app and the website stop matching.
10. **Hide what isn't ready instead of explaining it.** If a setting needs a paragraph to justify itself, ask whether it should be shown yet.
11. **Literal icons.** Pick the SF Symbol that is the thing: `camera`, not `camera.viewfinder`. Avoid decorative symbols, sparkles above all.
12. **Group related things.** A setting goes under the header it belongs to, not under a new header of its own.

An exception to 5 and 6: say plainly what a destructive action does (deleting an app, replacing its key). There the consequence matters more than brevity.

## Checklist for every new string

- Can it be one word? Two? Cut until it breaks, then add one back.
- Is it a name, or a sentence describing behavior? Make it a name.
- Does the page or section already say part of it? Cut that part.
- Is there a number or a choice in it? Move that into a control.
- Does it need helper text at all? If it does, is it one line starting with a verb?
- Would a picture explain it better?
- Does the icon literally show the thing?
- Run `.claude/skills/ui-labels/long-labels.py` to list on-screen strings over four words, and look hard at each one.

When you rename something, update the UI tests that find it by label.
