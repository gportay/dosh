.. SPDX-License-Identifier: LGPL-2.1-or-later

Requirements
============

`dosh(1)`_ is a `bash`_ script; it requires *bash(1)* 4.2 or later on the host.

*Note*: macOS comes with *bash(1)* 3.2; install a later version using one of
the third-party package managers Homebrew or MacPorts:

::

	$ brew install bash
	$ sudo port install bash

*Note*: The shell interpreter run in the container does not need to be
*bash(1)*; it defaults to ``/bin/sh`` (see
:ref:`DEFAULT SHELL INTERPRETER <default-shell-interpreter>`).
