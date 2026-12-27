# Framework Pro 13 · Arch Linux

The live desktop uses Hyprland, Waybar, Kitty, Zsh, Promptline and Neovim with a Gruvbox palette. Caps Lock sends Escape. Super corresponds to Command.

## Restore

1. Review packages.txt for the relevant installed Arch packages. Select the ones needed on the new machine. Avoid changing an existing bootloader during a desktop restore.
2. Back up existing files. Link individual files under .config and .local/bin to the same paths under your home directory. Link .zshrc, .zshenv and .promptlinex.sh as well. Keep private overrides in ~/.zshrc.local outside the repository.
3. Review the setup scripts before running them. setup-work-shell installs Zinit and shell dependencies. finish-work-setup installs font and editor dependencies and updates Kitty and Neovim font settings. Neovim uses vim-plug. nvim-revisions.txt records the installed plugin commits for reference. PlugInstall does not automatically pin these versions.
4. Validate with `hyprland --verify-config` and `nvim --headless +qa`. Open a fresh Kitty window to start Zsh.

## Optional YubiKey boot test

The live system retained its original password slot and default boot image. The FIDO2 token-only test succeeded before reboot. The alternate GRUB entry and its password fallback still need boot testing. This test image does not automatically follow kernel updates.

The boot directory contains reference templates only. Review the device paths, kernel version, root subvolume, secure boot state and bootloader before adapting. The .in scripts deliberately exit before making changes. @LUKS_UUID@ refers to the encrypted volume, @ESP_UUID@ to the EFI filesystem and @CANDIDATE_DIR@ to the temporary build directory. The reference cmdline is for the separate test image.

The repository excludes boot images, LUKS headers, enrollment data, PINs, recovery codes and private shell settings. It cannot recover an encrypted disk. Keep independent backups of your data and recovery material.

## Encrypted swap on merlin

Run `~/.local/bin/setup-btrfs-swap` in Kitty. The script expects the original
30 GiB swap partition and the LUKS2 root mapping on this Framework. It backs
up fstab under /root, creates the 36 GiB file in a separate @swap subvolume,
activates it, and retires the auto-discovered partition without erasing it.
Exclude @swap from snapshots. The retired partition may retain old swap data.

After a normal reboot run `~/.local/bin/setup-btrfs-swap check`. The only
active swap should be /swap/swapfile. This reports its current resume offset.
Recheck the offset after recreating or moving the file. Hibernation needs
separate resume configuration and testing for both kernel images.

## Lid sleep and low battery

After testing both resume entries, run `~/.local/bin/setup-framework-sleep`
with the lid open. It checks encrypted swap and Hypridle, backs up UPower,
and reloads logind without ending the session. Undocked lid closure requests
suspend followed by hibernation after two hours on AC or battery. While
suspended, systemd can hibernate sooner on a low-battery wake. While awake,
UPower requests hibernation at 5% (critical at 10%, low at 20%). Docked lid
closure is ignored. Hypridle continues to lock before sleep.

For a short test, save work, disconnect external displays and run
`~/.local/bin/setup-framework-sleep test`. Close the lid within five minutes
and leave it closed through the 90-second delay and power-off. After resume
run `~/.local/bin/setup-framework-sleep check` to remove the temporary delay
and review the sleep journal. The override also expires after five minutes
of awake time. Use `~/.local/bin/setup-framework-sleep restore` to undo the
lid and battery changes without changing swap or boot settings.

## Clipboard history

Run `~/.local/bin/setup-clipboard-history` from Kitty to install Cliphist and
activate the text and image watchers. Link the unit template under
`~/.config/systemd/user/` and the desktop entry under
`~/.local/share/applications/` when restoring these dotfiles. Hyprland starts
the watchers through `start-hypr-desktop` on subsequent logins.

Search Walker for **Clipboard history**, choose an item, then paste normally.
Escape leaves the clipboard unchanged. Cliphist stores copies on disk.
Items marked sensitive by wl-paste are skipped, but some applications copy
passwords as ordinary text. Use `cliphist wipe` to erase stored history.

## Neovim development environment

Link `.config/nvim/lua/work` alongside `work_lsp.lua`. Run
`~/.local/bin/setup-nvim-dev` from Kitty, then restart Neovim. The script
uses vim-plug for editor plugins, Mason for vtsls, the ESLint server, CodeLLDB
and the JS debugger, and the existing Arch Rust toolchain. It installs parsers
and tests actual language server attachment and formatting in temporary projects.
For shared formatter and linter files see [editor templates](editor-templates/README.md).

| Keys | Action |
| --- | --- |
| `,ff`, `,fg`, `,fs`, `,fr`, `,fd` | Find files, project text, symbols, references or diagnostics |
| `,rn`, `,ca`, `,ih`, `,xx` | Rename, code actions, inlay hints or diagnostics panel |
| `,fm`, `,ft`, `,ef` | Format, toggle formatting on save or apply ESLint fixes |
| `,gb`, `,gp`, `,gs` | Toggle blame, preview a hunk or stage a hunk |
| `,rr`, `,rd`, `,rm` | Rust run targets, debug targets or macro expansion |
| `,tt`, `,tf`, `,ta`, `,td`, `,ts`, `,to` | Test nearest, file, directory, debug nearest, summary or output |
| `,db`, `,dc`, `,di`, `,do`, `,du`, `,dq`, `,dv` | Breakpoint, continue, step in, over, out, terminate or toggle debugger UI |
| `vif`, `vaf`, `vic`, `vac` | Select inner or outer function or class where supported |

Run Neovim from the project root. Node can launch plain JS and TypeScript
with erasable syntax. For TSX or framework applications, use the project's
development server and attach to a running process or launch the Chromium
debug configuration. Browser launch requires a compatible Chrome or Chromium
installation. Rust debugging uses Cargo targets through Rustaceanvim.
