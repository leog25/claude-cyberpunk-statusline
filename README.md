# claude-cyberpunk-statusline

A minimal, fast, **cyberpunk-themed status line** for [Claude Code](https://docs.claude.com/en/docs/claude-code) — neon true-color, zero dependencies beyond `jq`, `git`, and `awk`.

It shows your current directory, git branch, and live context-window usage:

```
/Users/you/project | main | ctx:54.2k/200k (27%)
```

- **`cwd`** — neon pink-red
- **`branch`** — neon purple (falls back to `detached@<sha>` when headless; hidden outside a repo)
- **`ctx:used/size (pct)`** — electric cyan, updates as your context fills
- separators — neon yellow `|`

The context segment hides itself before the first API call and right after `/compact` (when usage data is `null`), so the line stays clean.

## Requirements

- A terminal with **24-bit true color** (most modern terminals: iTerm2, Ghostty, Kitty, WezTerm, Alacritty, recent Terminal.app, VS Code).
- [`jq`](https://jqlang.github.io/jq/) — `brew install jq` / `apt install jq`
- `git` and `awk` (preinstalled almost everywhere)

## Install

1. **Download the script** to your Claude config directory:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/leog25/claude-cyberpunk-statusline/main/statusline.sh \
     -o ~/.claude/statusline.sh
   ```

   (Or just copy `statusline.sh` anywhere you like.)

2. **Point Claude Code at it** by adding a `statusLine` block to `~/.claude/settings.json`:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "sh ~/.claude/statusline.sh",
       "refreshInterval": 2
     }
   }
   ```

   > Use an absolute path if `~` isn't expanded in your environment, e.g.
   > `"command": "sh /Users/you/.claude/statusline.sh"`.

3. **Restart Claude Code** (or start a new session). That's it.

## Test it without Claude Code

Pipe a sample payload straight into the script:

```sh
echo '{
  "workspace": { "current_dir": "'"$PWD"'" },
  "context_window": {
    "current_usage": {
      "input_tokens": 1200,
      "cache_creation_input_tokens": 8000,
      "cache_read_input_tokens": 45000
    },
    "context_window_size": 200000
  }
}' | sh statusline.sh
```

You should see the colored status line printed once.

## Customize the colors

The palette lives at the top of `statusline.sh` as `38;2;R;G;B` true-color escapes. Swap in your own RGB triples:

```sh
BLUE="${ESC}[1;38;2;0;229;255m"      # electric cyan-blue  -> ctx
PURPLE="${ESC}[1;38;2;186;104;255m"  # neon purple         -> branch
RED="${ESC}[1;38;2;255;42;102m"      # neon pink-red       -> cwd
YELLOW="${ESC}[1;38;2;252;238;10m"   # neon yellow         -> separators
```

## How it works

Claude Code pipes a JSON status payload to the command on each refresh. The script reads it from stdin with `jq`, pulls:

- `.workspace.current_dir` (falls back to `.cwd`) for the directory,
- the git branch via `git symbolic-ref` (or short SHA when detached),
- `.context_window.current_usage.*` + `.context_window.context_window_size` for token usage,

formats them, and prints a single colorized line. The context size is read dynamically, so it adapts to 200k or extended (1M) context windows automatically.

See the [Claude Code status line docs](https://docs.claude.com/en/docs/claude-code/statusline) for the full payload schema.

## License

[MIT](./LICENSE)
