#!/bin/sh
# SPDX-License-Identifier: MIT
#
# A Git helper script that automatically picks the correct GPG key matching the
# 'user.email' setting in a repository.
#
# Usage:
#   Add the following to the global user git configuration:
#
#       [gpg]
#           program = ~/.local/libexec/git/git-gpg-helper.sh
#
# Copyright (c) 2026 Jerry Xeo

# NOTE: When running lazygit in a float window of Neovim's built-in terminal,
# the inherited GPG_TTY still points to the (outer) terminal where Neovim is
# running rather than the floating (inner) terminal. The pinentry program
# spawned by `gpg-agent` (e.g., `pinentry-curses`) is not attached to the outer
# terminal session, so its screen size query returns 0x0 and fails with "Screen
# or window too small".
#
# Get the correct tty (the Neovim's floating terminal where lazygit is running)
if gpg_tty="$(tty 2>/dev/null)"; then
  export GPG_TTY="${gpg_tty}"
fi

email="$(git config user.email)" || exit
gpgkey="$(gpg --with-colons --list-secret-keys "${email}" 2>/dev/null \
  | awk -F: '$1 == "sec" {print $5; exit}')"

if [ -n "${gpgkey}" ]; then
  exec gpg -u "${gpgkey}" "$@"
else
  exec gpg "$@"
fi
