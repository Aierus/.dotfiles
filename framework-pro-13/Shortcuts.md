# Neovim shortcuts

Start in **Normal mode**. The leader is `,` (comma). Type keys in sequence.
Press `,` and pause to see available shortcuts in WhichKey.

## File explorer

Use `Ctrl+B` or `Ctrl+N` to toggle the sidebar and `,fe` to reveal the current file.
Inside the tree, press `Enter` to open, `a` to create, `r` to rename, `d` to delete,
or `g?` to see all actions. Press `Ctrl+W l` to return to the editor.

## Find and edit

| Keys | Action | Keys | Action |
| --- | --- | --- | --- |
| `,ff` | Find files | `,rn` | Rename symbol |
| `,fg` | Search project text | `,ca` or `,ac` | Show code actions |
| `,fs` | Find symbols in this file | `,qf` | Show quick fixes |
| `,fr` | Find references | `,ih` | Toggle inlay hints |
| `,fd` | Search diagnostics | `,xx` | Toggle diagnostics panel |
| `gd` | Go to definition | `,fm` | Format current buffer |
| `K` | Show documentation | `,ft` | Toggle format on save for this buffer |

Use `vif` to select a function body or `vaf` for the whole function.
Use `vic` and `vac` for classes where supported.

## Rust, TypeScript and Git

Rust starts with inline hints off. Pause on a variable to see its type in Airline.
Use `K` for details or `,ih` to toggle hints in this buffer.

| Keys | Action | Keys | Action |
| --- | --- | --- | --- |
| `,rr` | Choose Rust run target | `,gb` | Toggle Git blame |
| `,rd` | Choose Rust debug target | `,gp` | Preview Git hunk |
| `,rm` | Expand Rust macro | `,gs` | Stage Git hunk |
| `,ef` | Apply ESLint fixes when attached | | |

## Test and debug

| Keys | Action | Keys | Action |
| --- | --- | --- | --- |
| `,tt` | Run nearest test | `,db` | Toggle breakpoint |
| `,tf` | Run tests in this file | `,dc` | Start or continue debugging |
| `,ta` | Run tests in the working directory | `,di` | Step into |
| `,td` | Debug nearest test | `,do` | Step over |
| `,ts` | Toggle test summary | `,du` | Step out |
| `,to` | Open test output | `,dv` | Toggle debugger panes |
| | | `,dq` | Stop debugging |
