# Copyright (c) 2026 Gaël PORTAY
# SPDX-License-Identifier: LGPL-2.1-or-later
FROM ubuntu:22.04

# https://github.com/moby/moby/issues/4032
ARG DEBIAN_FRONTEND=noninteractive

# https://docs.docker.com/engine/install/debian/#uninstall-old-versions
RUN apt-get update && apt-get install -y docker.io

# https://podman.io/docs/installation#ubuntu
RUN apt-get update && apt-get install -y podman

# https://github.com/containerd/nerdctl/releases/tag/v2.4.3
RUN apt-get update && apt-get install -y wget \
 && wget https://github.com/containerd/nerdctl/releases/download/v2.4.3/nerdctl-2.4.3-linux-amd64.tar.gz \
 && tar Cxzvvf /usr/local/bin nerdctl-2.4.3-linux-amd64.tar.gz \
 && rm nerdctl-2.4.3-linux-amd64.tar.gz

# https://github.com/gportay/dosh/blob/master/tests.bash
RUN apt-get update && apt-get install -y sudo make fakeroot bash-completion zsh
RUN wget -O /etc/zsh/zshrc https://git.grml.org/f/grml-etc-core/etc/zsh/zshrc
USER nobody
WORKDIR /tmp
ENV USER=nobody
ENV HOME=/tmp
ENTRYPOINT ["/bin/echo","Hello, world!"]
