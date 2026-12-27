# Shared project settings

These files belong in the project repository. Commit them there so the CLI,
Neovim, VS Code and CI use the same rules. Keep a project's existing settings
when they differ. The Neovim installer leaves project files untouched.

## TypeScript and JavaScript

From a new project's root, copy the Prettier settings and install the project's
own formatter. Adapt the npm commands to your package manager.

```sh
templates="$HOME/.dotfiles/framework-pro-13/editor-templates"
cp -n "$templates/web/"{.prettierrc.json,.prettierignore} .
npm install --save-dev --save-exact prettier
npx prettier --check .
```

The template uses two spaces, single quotes, semicolons, trailing commas and
a print width of 100. Edit the JSON once for every editor. Conform prefers
the local Prettier binary and falls back to Arch's package. Without a Prettier
config, use `,fm` to format explicitly. Use `,ft` to toggle save formatting
for the current buffer. Files excluded by Prettier stay excluded.

For a TypeScript project without ESLint configuration, add the flat config
and its dependencies. It covers TS, TSX, MTS and CTS, and leaves layout
decisions to Prettier.

```sh
cp -n "$templates/web/eslint.config.mjs" .
npm install --save-dev eslint @eslint/js typescript typescript-eslint eslint-config-prettier
npx eslint .
```

Restart the language server after adding new tools. Use `,ef` for ESLint
fixes. Use your project's own Jest or Vitest installation and test config.

## Rust

Copy `rust/rustfmt.toml` into a Cargo workspace if it lacks a rustfmt config.
Run `cargo fmt --check` and `cargo clippy` from the workspace root. Keep
Clippy policy in Cargo.toml or clippy.toml alongside the source.

## VS Code

Copy the two optional files in `vscode/` into a project's `.vscode/` directory
or merge them into existing settings and recommendations. Install the relevant
recommended extensions. The VS Code settings select the formatters. Change
the formatting rules in the project files above.
