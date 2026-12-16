---
SPDX-License-Identifier: LGPL-2.1-or-later
---

# AGENTS.md

This file provides guidance to AI coding agents when working with code in this
repository. Only add instructions to this file if you've seen an AI agent mess
up that particular bit of logic in practice.

## Key Documentation

Always consult these files as needed:

- `README.md` — what dosh does, its options, and how to install it
- `dosh.1.adoc` — the manual page of dosh
- `CHANGELOG.md` — the changes of every release
- `docs/readthedocs/source/contributing.rst` — where to submit patches and bugs

## Build and Test Commands

- Run `make check` to check the shell scripts with shellcheck.
- Run `make tests` to run `tests.bash` with docker; run `make <cli>-test` to
  run it with another docker compatible CLI.
- Run `make ci` to run both, as the CI does.
- Never invent your own build commands; use the targets of the `Makefile`.

## Changes

- Keep changes as minimal as possible.
- Comment the code only for a weird situation; explain everything else in
  the commit message.

## Shell Scripts

- Always use `#!/usr/bin/env bash` in shebangs, never `#!/bin/bash`: macOS
  ships bash 3.2 in `/bin` while dosh needs bash 4.2+. Debian maintainer
  scripts (`debian/*.postinst`, `debian/*.prerm`...) keep `#!/bin/sh`.
- Never name a specific docker engine in code comments; say docker compatible
  CLIs instead. Commit messages may name it and quote its output.

## Options

- When adding a dosh option, add it to the usage of `dosh`, to
  `dosh.1.adoc`, to `bash-completion`, to the usage of
  `support/docker-shell`, and test it in `tests.bash`.

## Copyright

- When a commit bumps the year of a `Copyright` header, or adds a file, update
  the matching `Files:` stanza of `debian/copyright` in the same commit.

## Documentation

- When building documentation pages from `README.md`, use its text strictly;
  do not add new prose.
- Pin the Sphinx dependencies in the docs `requirements.txt` only; keep the
  Sphinx `Dockerfile` unpinned.

## Commit Messages

Follow the style of the Linux kernel, with a linear history. Be concise.

### Subject

- Use `scope: verb the thing`, lowercase after the colon, in the imperative
  mood, with no trailing period; the scope is the file or the component
  changed: `dosh`, `Makefile`, `cqfd`, `doc`, `README.md`, `PKGBUILD`...
- Capitalize the first word if there is no scope (repository-wide, CI or
  packaging changes), e.g. `Add Homebrew formula`.
- Keep it within 50 characters, as a best effort; never sacrifice
  readability for it.
- Keep git's quoting for reverts and fixes: `Revert "doc: ..."`.

### Body

- Wrap at 72 columns.
- First paragraph: the current state or the problem, in the present tense.
- Second paragraph: what the commit does, starting with `This <verb>s ...`;
  add side changes with `Also, ...`.
- Name new options with their environment variables.
- Cite external sources as footnotes: `Imported from here[1].` and
  `[1]: https://...`.
- A trivial change may have a subject only.

### Example

```
dosh: add --no-init option

The init process bind mounts its read-only binary at /sbin/docker-init;
that mount shares the device of the build directory if both are on the
same host filesystem. rpm 5 looks up the filesystem of the files it
installs by device in the mount table, and refuses to install packages
on the read-only /sbin/docker-init filesystem (i.e. bitbake dizzy).

This adds the option --no-init and the environment variable DOSH_NO_INIT
to run without an init process inside the container.
```
