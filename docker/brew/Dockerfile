# Copyright (c) 2026 Gaël PORTAY
# SPDX-License-Identifier: LGPL-2.1-or-later
FROM homebrew/brew:latest
ARG DOSH_UID=1000
ARG DOSH_GID=1000
ENV HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_ENV_HINTS=1
RUN brew update && brew install asciidoctor bash coreutils
USER root
RUN chown -R "$DOSH_UID:$DOSH_GID" /home/linuxbrew
USER linuxbrew
CMD ["/bin/bash", "-c", "brew tap-new --no-git local/github-workflows && cp Formula/*.rb \"$(brew --repository local/github-workflows)/Formula/\" && brew install --build-bottle local/github-workflows/github-workflows-helloworld && brew test gportay/dosh/dosh && brew audit --strict gportay/dosh/dosh && brew bottle gportay/dosh/dosh"]
