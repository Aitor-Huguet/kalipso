# Ask in the editor

Ask Claude about the code in front of you, have it rewrite a selection or fix a problem, all from a
popover by the cursor, then hand the thread to a full Claude Code session. About ten minutes.

You need Claude Code installed and logged in: the first Claude tab offers both. These requests use
your Claude plan like any other prompt.

## Ask about a selection

```keys
Ctrl+P  Find a file and open it
Shift+↓  Select a few lines
Ctrl+K  Open the popover by the cursor, in Ask mode
"where does 12.42 come from?"  Ask, then press Enter
```

The answer streams into the popover. Ask a follow-up and Claude keeps the thread. With nothing
selected, the question is about the cursor's line.

## Have Claude edit it

```keys
Ctrl+K  Open the popover on a selection
Tab  Switch from Ask to Edit
"take the range as a parameter"  Describe the change, then press Enter
Ctrl+Z  Undo it, if you don't like it
Ctrl+S  Save, if you do
```

The change lands in the file as one step, selected, so one Ctrl+Z takes all of it back. Nothing is
saved until you press Ctrl+S. With no selection, Edit writes code at the cursor.

## Fix a problem

With a [language server](../language-servers.md) running, problems show next to their lines. Some, like
Rust's type errors, only show once the file is saved.

```keys
Ctrl+S  Save, so the server checks the file
F8  Go to the next problem. The first time, say y to start the server, then F8 again
Ctrl+K  Opens in Edit mode, with "Fix: " and the problem typed
Enter  Have Claude fix that line
```

In the video, the edit before gave `height` a second parameter, so the line that calls it with one is
the problem Claude fixes.

## Carry on in a session

When a question outgrows the popover, take it to a Claude Code tab, where Claude can read other
files and run tools.

```keys
Alt+K  In the popover: carry the thread on in a new Claude Code tab
Esc  Close the popover, and stop Claude if it's still writing
```

Outside the popover, Alt+K mentions the open file in Claude's prompt instead, as `@path`, with
`#L5-10` for the selected lines.

## Turn on suggestions

**Claude ▴** in the footer has **Suggest code as you type**, off by default. Turn it on, type, and
pause at the end of a line: Claude's suggestion shows dim after the cursor.

```keys
Tab  Take the suggestion
Esc  Put it away. Any other key does too
```

The popover and suggestions run `claude -p` with Sonnet 5.5, at low effort, with no tools or project
settings, and save nothing. Suggestions ask after every pause in your typing, so they use your plan
the most, and each can take a few seconds. More in
[Ask Claude in the editor](../editor.md#ask-claude-in-the-editor).

Next: [Find and read](06-find-and-read.md).
