---
title: "News"
permalink: /news/
excerpt: "dosh releases and announcements."
classes:
  - wide
  - dosh-news
---

## 2026

### dosh runs with <mark>nerdctl</mark>

<p><time datetime="2026-12-11">11 December 2026</time></p>

dosh now runs with [nerdctl], the Docker-compatible command line for
[containerd]! It was briefly tested; feedback is welcome. Tell dosh to run
nerdctl with `DOSH_DOCKER`, or use the new wrapper `nsh` shipped with dosh. The
option `--no-auto-context` is fixed on the way. See the [compatibility] page.

### <mark>1000 commits</mark> and a new web site

<p><time datetime="2026-11-25">25 November 2026</time></p>

dosh is 1000 commits old! Nearly ten years after its first commit, dosh marks
the milestone with a brand new web site, hosted by [GitHub Pages] at
[www.portay.io/dosh][web site].

### A new <mark>identity</mark> for dosh

<p><time datetime="2026-11-23">23 November 2026</time></p>

dosh has a new identity! Its logo is a terminal prompt in a container, topped
with the four shades of teal of its new palette.

<img class="align-center" src="{{ '/assets/images/dosh-social-preview.svg' | relative_url }}" alt="The dosh logo, and A shell for Docker!" width="640" height="320">

### dosh documentation on <mark>Read the Docs</mark>

<p><time datetime="2026-11-18">18 November 2026</time></p>

The dosh documentation is now on [Read the Docs]! It covers the installation,
the requirements, the cross-platform builds, Podman, and more.

### <mark>dosh 9</mark> released

<p><time datetime="2026-01-12">12 January 2026</time></p>

dosh 9 is out! It adds the `--cache-directory` and `--rc` options, prints the
commands and the raw build process when `--verbose`, and adds the `Running`
image status. Images are now built from the `Dockerfile`'s parent directory,
cached by backend, and never garbage collected while a container is running.
See the [CHANGELOG][changelog-9] for details.

Grab the [dosh 9 release][release-9].

## 2025

### <mark>dosh 8</mark> released

<p><time datetime="2025-08-01">1 August 2025</time></p>

dosh 8 is out! It adds the `--platform` option and the `DOSH_PLATFORM`
environment variable to support [multi-platform] images, and the `--parent`
option to bind mount the parent directory. The `--ls` output gets a `PLATFORM`
column. It also fixes relative paths with `--working-directory` and the
collection of unused images. See the [CHANGELOG][changelog-8] for details.

Grab the [dosh 8 release][release-8].

### <mark>dosh 7</mark> released

<p><time datetime="2025-07-01">1 July 2025</time></p>

dosh 7 is out! It is packaged for Debian and Fedora, and ships the [cqfd]
wrapper and the `docker-cqfd` plugin. It adds the `--sudo` and `--groups`
options, the `DOSH_DOCKER_HOST` environment variable, and the username to the
image tag. See the [changes][changes-7] for details.

Grab the [dosh 7 release][release-7].

## 2024

### <mark>dosh 6</mark> released

<p><time datetime="2024-01-30">30 January 2024</time></p>

dosh 6 is out! It adds the `--working-directory` option, and the `docker-sh`
and `docker-bash` CLI plugins. It sets the working directory for `docker exec`
as well, and fixes extra arguments containing whitespaces. See the
[changes][changes-6] for details.

Grab the [dosh 6 release][release-6].

## 2023

### <mark>dosh 5</mark> released

<p><time datetime="2023-11-13">13 November 2023</time></p>

dosh 5 is out! It adds the `DOSH_UID`, `DOSH_GID`, `DOSH_GROUPS` and
`DOSH_HOME` build arguments, and fixes interactive shells with non-POSIX
options. See the [changes][changes-5] for details.

Grab the [dosh 5 release][release-5].

### <mark>dosh 4</mark> released

<p><time datetime="2023-05-01">1 May 2023</time></p>

dosh 4 is out! It adds the `--ls`, `--gc`, `--attach`, `--kill` and `--rm`
options, and the `docker-shell` CLI plugin. `DOCKER` is renamed to
`DOSH_DOCKER`, and images are cached in `XDG_CACHE_HOME`. See the
[changes][changes-4] for details.

Grab the [dosh 4 release][release-4].

## 2020

### <mark>dosh 3</mark> released

<p><time datetime="2020-03-20">20 March 2020</time></p>

dosh 3 is out! It adds the `--mount-options` option. See the
[changes][changes-3] for details.

Grab the [dosh 3 release][release-3].

### <mark>dosh 2</mark> released

<p><time datetime="2020-02-02">2 February 2020</time></p>

dosh 2 is out! It follows the 1.x releases, which pass the options of the
shell interpreters through, and add the `--shell`, `--rebuild`, `--rmi`,
`--tag`, `--dry-run`, `--context`, `--no-auto-context`, `--no-extra-options`
and `--dind` options, the `DOSHLVL` and `DOSH_DOCKERFILE` environment
variables, and the extra options of the docker commands. dosh 2 adds the
user-wide `~/.dosh_profile` and the `--no-doshrc` option, and removes the
deprecated `.doshrc` file and `--no-do` option. See the [changes][changes-2]
for details.

Grab the [dosh 2 release][release-2].

## 2017

### <mark>dosh 1.0</mark> released

<p><time datetime="2017-08-20">20 August 2017</time></p>

dosh 1.0 is out, its initial release! It runs your shell, as you, in a container
built from your `Dockerfile`, with the working directory bind mounted. It reads
the commands with `-c`, `-i` or `-s`, and has the `--dockerfile`,
`--directory`, `--root`, `--home`, `--detach` and `--exec` options.

Grab the [dosh 1.0 release][release-1.0].

### The <mark>first commit</mark> of dosh

<p><time datetime="2017-02-01">1 February 2017</time></p>

dosh starts with the [first commit][first-commit] of a repository named
docker-scripts, for "some scripts on top of Docker". Its script `dsh` becomes a
standalone project, dosh, two days before its initial release.

## CQFD
{: .dosh-news__origin}

dosh takes its inspiration from [CQFD][cqfd], which replaces the virtual
machines that build the projects for a specific system with containers; dosh
drops the configuration file and directories of CQFD, and uses only a
`Dockerfile`.

[GitHub Pages]: https://pages.github.com/
[compatibility]: {{ "/compatibility/" | relative_url }}
[cqfd]: https://github.com/savoirfairelinux/cqfd
[containerd]: https://github.com/containerd/containerd
[nerdctl]: https://github.com/containerd/nerdctl
[Read the Docs]: https://dosh.readthedocs.io/
[web site]: https://www.portay.io/dosh/
[multi-platform]: https://docs.docker.com/build/building/multi-platform/
[changelog-9]: https://github.com/gportay/dosh/blob/9/CHANGELOG.md
[changelog-8]: https://github.com/gportay/dosh/blob/8/CHANGELOG.md
[changes-7]: https://github.com/gportay/dosh/compare/6...7
[changes-6]: https://github.com/gportay/dosh/compare/5...6
[changes-5]: https://github.com/gportay/dosh/compare/4...5
[changes-4]: https://github.com/gportay/dosh/compare/3...4
[changes-3]: https://github.com/gportay/dosh/compare/2...3
[changes-2]: https://github.com/gportay/dosh/compare/1.0...2
[release-9]: https://github.com/gportay/dosh/releases/tag/9
[release-8]: https://github.com/gportay/dosh/releases/tag/8
[release-7]: https://github.com/gportay/dosh/releases/tag/7
[release-6]: https://github.com/gportay/dosh/releases/tag/6
[release-5]: https://github.com/gportay/dosh/releases/tag/5
[release-4]: https://github.com/gportay/dosh/releases/tag/4
[release-3]: https://github.com/gportay/dosh/releases/tag/3
[release-2]: https://github.com/gportay/dosh/releases/tag/2
[release-1.0]: https://github.com/gportay/dosh/releases/tag/1.0
[first-commit]: https://github.com/gportay/dosh/commit/3e92e2651c41e741ec4b82e4466797bfdd9ea764
