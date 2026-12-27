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
