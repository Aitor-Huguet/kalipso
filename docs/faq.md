# FAQ

Short answers to what people ask first, each with a link to the whole story.

## Is Kalipso free?

Yes. Kalipso and kalipso-cli are open source under the [MIT License](../LICENSE): free to use, change
and ship, commercially too. The coding agents you run in it bill through their own plans and
providers, as they do on their own.

## Which coding agents does it run?

Twelve agents' own CLIs, unmodified: Claude Code, Codex, Antigravity CLI, OpenCode, Copilot CLI,
Aider, Qwen Code, Cursor CLI, Amp, Crush, Goose and Droid, plus plain terminals. Alt+T opens a tab and
asks which to run, and a missing one offers its official installer. Run as many sessions as you like,
side by side, two of the same agent included. See
[Terminal pane: agents and shells](cli.md#terminal-pane-agents-and-shells).

## Do I need Claude Code?

No, but it's where Kalipso starts: the first tab of every project runs Claude Code, and offers
Anthropic's installer if it's missing. Ctrl+K in the editor and the commit and pull request writers
use Claude too. Every other agent works without it.

## Does Kalipso see my API keys or logins?

No. Each agent logs in its own way, with your own account, settings and permission rules, and
Kalipso never sees those credentials. API keys are also removed from the environment of the
[language servers](language-servers.md) it starts.

## Does it collect telemetry?

No. Kalipso sends no usage data and needs no account. It checks GitHub for releases every hour and
fetches the footer's market quotes, and both can be turned off. Every request is listed on the
[privacy page](https://kalipso.sh/privacy/).

## Kalipso or kalipso-cli?

**kalipso-cli** is the IDE itself, in any terminal you already use. **Kalipso** is a desktop terminal,
WezTerm with ten themes and FiraCode Nerd Font, that opens kalipso-cli for you. Install both, or just
kalipso-cli. See the [overview](index.md).

## Does it work on Windows?

The Kalipso window runs on Windows x86_64. kalipso-cli runs in WSL: run the CLI-only installer in a
WSL terminal, then use `kalipso-cli` there. See [Installation](installation.md#kalipso-cli-terminal-ide).

## Can I use it over SSH?

Yes. kalipso-cli is one program that runs in any terminal, so install it on the server and run it
there. It's prebuilt for Linux x86_64 with glibc 2.39 or newer and for Apple silicon, and builds from
source anywhere else.

## Does it work inside tmux?

Yes. If your tmux config binds the Alt+arrow keys, pass them on to kalipso-cli while it runs: the
lines to add are in [Troubleshooting](troubleshooting.md#tmux).

## Alt keys do nothing

Your terminal keeps them for itself. On macOS, make Option act as Alt. The fixes for each terminal
are in [Troubleshooting](troubleshooting.md#alt-keys-dont-reach-kalipso-cli), and clicking a pane
always works meanwhile.

## Does the editor have completion or a Vim mode?

Not yet. It highlights over 180 languages and file formats, previews Markdown, SVG and pictures, and
its language servers give go to definition and problems. Completion, hover, rename, editor splits,
multi-cursor and a Vim mode are on the [not built yet](cli.md#not-built-yet) list.

## How do updates work?

kalipso-cli checks for a release every hour. When one is out, it asks once you've paused with
nothing unsaved, checks the download's SHA-256, then reopens in the same folder with Claude's
conversation intact. The version button at the right end of the footer turns the check off. See
[Updates](installation.md#updates).

## Where are my settings?

kalipso-cli keeps them in `~/.config/kalipso`. Claude Code and the other agents keep their own, such
as `~/.claude`.

## How do I uninstall it?

Delete the files listed in [Uninstalling](installation.md#uninstalling). Your projects and the
agents' settings stay where they are.
