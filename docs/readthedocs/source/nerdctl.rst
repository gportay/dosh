.. SPDX-License-Identifier: LGPL-2.1-or-later

Use nerdctl
===========

`nerdctl`_ is a `docker`_-compatible command line for `containerd`_ providing
the same command line interface, and it can replace `docker`_ as well.

Add the following two lines to the shell ``~/.profile`` to tell *dosh* to use
``/usr/bin/nerdctl`` to run ``docker`` commands:

::

	DOSH_DOCKER="/usr/bin/nerdctl"
	export DOSH_DOCKER

Also, disable the context using the option ``--no-auto-context``.

*Note*: `nerdctl`_ builds the images using `BuildKit`_; its daemon
``buildkitd`` must be running. For rootless containers, install it using the
command ``containerd-rootless-setuptool.sh install-buildkit``.

Alternatively, use the convenient wrapper script `nsh`_ to run `dosh`_ using
`nerdctl`_ underneath without touching the shell and *dosh* files.
