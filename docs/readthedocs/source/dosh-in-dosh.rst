.. SPDX-License-Identifier: LGPL-2.1-or-later

Dosh-in-dosh
============

`dosh`_ allows nested dosh containers using the option ``--dind``.

A `dosh`_ container runs a shell as its entrypoint, and it cannot start the
docker daemon. Instead, `dosh`_ bind mounts itself and the docker daemon socket
into the containers, in cascade, so the docker clients in the containers
communicate directly with the docker daemon of the host.

The name of the dosh-in-dosh option ``--dind`` is misleading: it runs the docker
client in the *docker-outside-of-docker* mode (aka dood), and not in the
*docker-in-docker* mode (aka dind) as the option name suggests.
