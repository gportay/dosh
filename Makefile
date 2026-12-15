#
# Copyright 2017-2020,2023-2026 Gaël PORTAY
#
# SPDX-License-Identifier: LGPL-2.1-or-later
#

PREFIX ?= /usr/local
VERSION ?= $(shell bash dosh --version)
VPATH := $(CURDIR)/support
MAKEFLAGS += --no-print-directory

.PHONY: all
all:
	@eval $$(cat /etc/os*release); echo $$NAME; uname -m

.PHONY: html
html: PATH := $(CURDIR):$(PATH)
html: SHELL = dosh
html: .SHELLFLAGS = --dockerfile docker/sphinx/Dockerfile -c
html:
	$(MAKE) -C docs/readthedocs $@

.PHONY: pdf
pdf: PATH := $(CURDIR):$(PATH)
pdf: SHELL = dosh
pdf: .SHELLFLAGS = --dockerfile docker/sphinx-latexpdf/Dockerfile -c
pdf:
	$(MAKE) -C docs/readthedocs latexpdf

.PHONY: man
man: PATH := $(CURDIR):$(PATH)
man: SHELL = dosh
man: .SHELLFLAGS = --dockerfile docker/asciidoctor/Dockerfile -c
man: cqfd.1.gz cqfdrc.5.gz dosh.1.gz

.PHONY: serve
serve: PATH := $(CURDIR):$(PATH)
serve: SHELL = dosh
serve: .SHELLFLAGS = --dockerfile docker/jekyll/Dockerfile -c
serve:
	cd docs/gh-pages && bundle exec jekyll serve --host 0.0.0.0 --livereload --destination /tmp/_site

.PHONY: demo
demo: DEMO_DIRECTORY ?= $(HOME)/demo
demo: PATH := /usr/lib/dosh/bin:$(PATH)
demo:
	mkdir -p $(DEMO_DIRECTORY)/docker
	echo "FROM ubuntu:16.04" >$(DEMO_DIRECTORY)/docker/Dockerfile
	-cd $(DEMO_DIRECTORY) && dosh --rmi
	-cd $(DEMO_DIRECTORY) && linux-arm64-dosh --rmi
	rm $(DEMO_DIRECTORY)/docker/Dockerfile
	rmdir $(DEMO_DIRECTORY)/docker
	-docker rmi ubuntu:16.04
	support/record-demo $(DEMO_DIRECTORY) dosh-demo.json
	support/render-demo dosh-demo.json docs/gh-pages/assets/images/dosh-demo.svg

.PHONY: demo-wsl
demo-wsl: DEMO_DIRECTORY ?= $(HOME)/demo
demo-wsl:
	mkdir -p $(DEMO_DIRECTORY)/docker
	echo "FROM fedora:45" >$(DEMO_DIRECTORY)/docker/Dockerfile
	-cd $(DEMO_DIRECTORY) && dosh --rmi
	rm $(DEMO_DIRECTORY)/docker/Dockerfile
	rmdir $(DEMO_DIRECTORY)/docker
	-docker rmi fedora:45
	support/record-demo --wsl $(DEMO_DIRECTORY) dosh-demo-wsl.json
	support/render-demo dosh-demo-wsl.json docs/gh-pages/assets/images/dosh-demo-wsl.svg

.PHONY: install-world
install-world: install-all
install-world: install-linux-amd64-dosh
install-world: install-linux-386-dosh
install-world: install-linux-arm64-dosh
install-world: install-linux-arm-dosh
install-world: install-linux-arm-v6-dosh
install-world: install-linux-arm-v7-dosh
install-world: install-linux-ppc64le-dosh
install-world: install-linux-riscv64-dosh
install-world: install-linux-s390x-dosh
install-world: install-posh
install-world: install-nsh
install-world: install-doshx
install-world: install-zdosh
install-world: install-cqfd
install-world: install-docker-cli-plugin-cqfd

.PHONY: install-all
install-all: install
install-all: install-man
install-all: install-bash-completion
install-all: install-docker-cli-plugin

.PHONY: install
install:
	install -D -m 755 dosh $(DESTDIR)$(PREFIX)/bin/dosh
	case "$(PREFIX)" in \
	/usr|/usr/local|"$$HOME/.local") ;; \
	*) sed -e 's,/usr/local/share/dosh/rc.d:,$(PREFIX)/share/dosh/rc.d:&,' dosh >$(DESTDIR)$(PREFIX)/bin/dosh;; \
	esac
	install -D -m 644 git.rc $(DESTDIR)$(PREFIX)/share/dosh/rc.d/git.rc
	install -D -m 644 history.rc $(DESTDIR)$(PREFIX)/share/dosh/rc.d/history.rc
	install -D -m 644 shell.rc $(DESTDIR)$(PREFIX)/share/dosh/rc.d/shell.rc
	install -D -m 644 ssh-agent.rc $(DESTDIR)$(PREFIX)/share/dosh/rc.d/ssh-agent.rc
	install -D -m 644 ssh.rc $(DESTDIR)$(PREFIX)/share/dosh/rc.d/ssh.rc
	install -D -m 644 x11.rc $(DESTDIR)$(PREFIX)/share/dosh/rc.d/x11.rc
	install -D -m 644 docker/buildroot/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/buildroot/Dockerfile
	install -D -m 644 docker/buildroot/apt-sources.list $(DESTDIR)$(PREFIX)/share/dosh/docker/buildroot/apt-sources.list
	install -D -m 644 docker/brew/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/brew/Dockerfile
	install -D -m 644 docker/deb/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/deb/Dockerfile
	install -D -m 644 docker/kas/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/kas/Dockerfile
	install -D -m 644 docker/pkg/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/pkg/Dockerfile
	install -D -m 644 docker/raspberrypios/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/raspberrypios/Dockerfile
	install -D -m 644 docker/raspberrypios/raspberrypi-archive-stable.gpg $(DESTDIR)$(PREFIX)/share/dosh/docker/raspberrypios/raspberrypi-archive-stable.gpg
	install -D -m 644 docker/raspberrypios/raspi.list $(DESTDIR)$(PREFIX)/share/dosh/docker/raspberrypios/raspi.list
	install -D -m 644 docker/rpm/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/rpm/Dockerfile
	install -D -m 644 docker/ubuntu/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/ubuntu/Dockerfile
	install -D -m 644 docker/yocto/Dockerfile $(DESTDIR)$(PREFIX)/share/dosh/docker/yocto/Dockerfile
	install -D -m 755 support/doshx $(DESTDIR)$(PREFIX)/share/dosh/support/doshx
	install -D -m 755 support/nsh $(DESTDIR)$(PREFIX)/share/dosh/support/nsh
	install -D -m 755 support/posh $(DESTDIR)$(PREFIX)/share/dosh/support/posh
	install -D -m 755 support/sedosh $(DESTDIR)$(PREFIX)/share/dosh/support/sedosh
	install -D -m 755 support/zdosh $(DESTDIR)$(PREFIX)/share/dosh/support/zdosh
	install -D -m 644 support/dot-profile $(DESTDIR)$(PREFIX)/share/dosh/support/dot-profile
	install -D -m 755 support/cqfd $(DESTDIR)$(PREFIX)/share/dosh/support/cqfd

.PHONY: install-pdf
install-pdf:
	install -D -m 644 docs/readthedocs/build/latex/dosh.pdf $(DESTDIR)$(PREFIX)/share/doc/dosh/dosh.pdf

.PHONY: install-html
install-html:
	install -d $(DESTDIR)$(PREFIX)/share/doc/dosh
	cp -R docs/readthedocs/build/html/. $(DESTDIR)$(PREFIX)/share/doc/dosh/

.PHONY: install-man
install-man:
	install -D -m 644 dosh.1.gz $(DESTDIR)$(PREFIX)/share/man/man1/dosh.1.gz

.PHONY: install-cqfd-man
install-cqfd-man:
	install -D -m 644 cqfd.1.gz $(DESTDIR)$(PREFIX)/share/man/man1/cqfd.1.gz
	install -D -m 644 cqfdrc.5.gz $(DESTDIR)$(PREFIX)/share/man/man5/cqfdrc.5.gz

.PHONY: install-bash-completion
install-bash-completion:
	completionsdir=$${BASHCOMPLETIONSDIR:-$$(pkg-config --define-variable=prefix=$(PREFIX) \
	                                                    --variable=completionsdir \
	                                                    bash-completion)}; \
	if [ -n "$$completionsdir" ]; then \
		install -D -m 644 bash-completion $(DESTDIR)$$completionsdir/dosh; \
		case "$(PREFIX)" in \
		/usr|/usr/local|"$$HOME/.local") ;; \
		*) sed -e 's,/usr/local/share/dosh/rc.d:,$(PREFIX)/share/dosh/rc.d:&,' bash-completion >$(DESTDIR)$$completionsdir/dosh;; \
		esac; \
	fi

.PHONY: install-docker-cli-plugin
install-docker-cli-plugin: DOCKER_CLI_PLUGIN_SHELLS ?= sh bash zsh
install-docker-cli-plugin: DOCKERLIBDIR ?= $(PREFIX)/lib/docker
install-docker-cli-plugin:
	install -D -m 755 support/docker-shell $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-shell
	for sh in $(DOCKER_CLI_PLUGIN_SHELLS); do \
		$(MAKE) --no-print-directory install-docker-cli-plugin-$$sh; \
	done

.PHONY: install-docker-cli-plugin-cqfd
install-docker-cli-plugin-cqfd: DOCKERLIBDIR ?= $(PREFIX)/lib/docker
install-docker-cli-plugin-cqfd:
	install -D -m 755 support/docker-cqfd $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-cqfd

install-docker-cli-plugin-sh:
install-docker-cli-plugin-bash:
install-docker-cli-plugin-zsh:
install-docker-cli-plugin-%: DOCKERLIBDIR ?= $(PREFIX)/lib/docker
install-docker-cli-plugin-%:
	ln -sf docker-shell $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-$*

.PHONY: install-linux-platforms
install-linux-platforms: install-linux-amd64-dosh
install-linux-platforms: install-linux-386-dosh
install-linux-platforms: install-linux-arm64-dosh
install-linux-platforms: install-linux-arm-dosh
install-linux-platforms: install-linux-arm-v6-dosh
install-linux-platforms: install-linux-arm-v7-dosh
install-linux-platforms: install-linux-ppc64le-dosh
install-linux-platforms: install-linux-riscv64-dosh
install-linux-platforms: install-linux-s390x-dosh
install-linux-platforms:

install-linux-amd64-dosh:
install-linux-386-dosh:
install-linux-arm64-dosh:
install-linux-arm-dosh:
install-linux-arm-v6-dosh:
install-linux-arm-v7-dosh:
install-linux-ppc64le-dosh:
install-linux-riscv64-dosh:
install-linux-s390x-dosh:
install-linux-%-dosh:
	install -d $(DESTDIR)$(PREFIX)/lib/dosh/bin
	ln -sf ../../../bin/dosh $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-$*-dosh

install-posh:
install-nsh:
install-doshx:
install-zdosh:
install-%:
	install -D -m 755 support/$* $(DESTDIR)$(PREFIX)/bin/$*

install-cqfd: install-cqfd-man

.PHONY: uninstall
uninstall: DOCKERLIBDIR ?= $(PREFIX)/lib/docker
uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/dosh
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/rc.d/git.rc
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/rc.d/history.rc
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/rc.d/shell.rc
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/rc.d/ssh-agent.rc
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/rc.d/ssh.rc
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/rc.d/x11.rc
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/buildroot/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/buildroot/apt-sources.list
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/brew/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/deb/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/kas/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/pkg/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/raspberrypios/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/raspberrypios/raspberrypi-archive-stable.gpg
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/raspberrypios/raspi.list
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/rpm/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/ubuntu/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/docker/yocto/Dockerfile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/support/doshx
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/support/nsh
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/support/posh
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/support/sedosh
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/support/zdosh
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/support/dot-profile
	rm -f $(DESTDIR)$(PREFIX)/share/dosh/support/cqfd
	rm -Rf $(DESTDIR)$(PREFIX)/share/doc/dosh
	rm -f $(DESTDIR)$(PREFIX)/share/man/man1/dosh.1.gz
	rm -f $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-shell
	rm -f $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-sh
	rm -f $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-bash
	rm -f $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-zsh
	rm -f $(DESTDIR)$(DOCKERLIBDIR)/cli-plugins/docker-cqfd
	completionsdir=$${BASHCOMPLETIONSDIR:-$$(pkg-config --define-variable=prefix=$(PREFIX) \
	                                                    --variable=completionsdir \
	                                                    bash-completion)}; \
	if [ -n "$$completionsdir" ]; then \
		rm -f $(DESTDIR)$$completionsdir/dosh; \
	fi
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-amd64-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-386-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-arm64-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-arm-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-arm-v6-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-arm-v7-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-ppc64le-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-riscv64-dosh
	rm -f $(DESTDIR)$(PREFIX)/lib/dosh/bin/linux-s390x-dosh
	rm -f $(DESTDIR)$(PREFIX)/bin/posh
	rm -f $(DESTDIR)$(PREFIX)/bin/nsh
	rm -f $(DESTDIR)$(PREFIX)/bin/doshx
	rm -f $(DESTDIR)$(PREFIX)/bin/zdosh
	rm -f $(DESTDIR)$(PREFIX)/bin/cqfd
	rm -f $(DESTDIR)$(PREFIX)/share/man/man1/cqfd.1.gz
	rm -f $(DESTDIR)$(PREFIX)/share/man/man5/cqfdrc.5.gz

.PHONY: user-install-world
user-install-world: user-install-all
user-install-world: user-install-linux-amd64-dosh
user-install-world: user-install-linux-386-dosh
user-install-world: user-install-linux-arm64-dosh
user-install-world: user-install-linux-arm-dosh
user-install-world: user-install-linux-arm-v6-dosh
user-install-world: user-install-linux-arm-v7-dosh
user-install-world: user-install-linux-ppc64le-dosh
user-install-world: user-install-linux-riscv64-dosh
user-install-world: user-install-linux-s390x-dosh
user-install-world: user-install-posh
user-install-world: user-install-nsh
user-install-world: user-install-doshx
user-install-world: user-install-zdosh
user-install-world: user-install-cqfd
user-install-world: user-install-docker-cli-plugin-cqfd

.PHONY: user-install-all
user-install-all: user-install
user-install-all: user-install-man
user-install-all: user-install-bash-completion
user-install-all: user-install-docker-cli-plugin

user-install:
user-install-html:
user-install-pdf:
user-install-man:
user-install-bash-completion:
user-install-docker-cli-plugin:
user-install-docker-cli-plugin-sh:
user-install-docker-cli-plugin-bash:
user-install-docker-cli-plugin-zsh:
user-install-linux-platforms:
user-install-linux-amd64-dosh:
user-install-linux-386-dosh:
user-install-linux-arm64-dosh:
user-install-linux-arm-dosh:
user-install-linux-arm-v6-dosh:
user-install-linux-arm-v7-dosh:
user-install-linux-ppc64le-dosh:
user-install-linux-riscv64-dosh:
user-install-linux-s390x-dosh:
user-install-posh:
user-install-nsh:
user-install-doshx:
user-install-zdosh:
user-install-cqfd:
user-uninstall:
user-%:
	$(MAKE) $* PREFIX=$$HOME/.local BASHCOMPLETIONSDIR=$$HOME/.local/share/bash-completion/completions DOCKERLIBDIR=$$HOME/.docker

.PHONY: ci
ci: export EXIT_ON_ERROR = 1
ci: export DO_RMI_TESTS = 1
ci: check tests

DO_RMI_TESTS ?=
.PHONY: test tests
test tests: docker-test

docker-test:
podman-test: export PODMAN_USERNS = keep-id
nerdctl-test podman-test: export no_auto_context = 1
nerdctl-test podman-test:
%-test:
	@DO_RMI_TESTS=$(DO_RMI_TESTS) DOCKER=$* ./tests.bash

.PHONY: check
check: dosh git.rc history.rc shell.rc ssh-agent.rc ssh.rc x11.rc
check: support/armv6-dosh support/armv7-dosh support/cqfd support/docker-cqfd support/docker-shell support/doshx support/dot-profile support/nsh support/posh support/sedosh support/zdosh
check: dosh
	shellcheck --exclude=SC1090 --exclude=SC1091 --shell bash $^

ifneq (,$(BUMP_VERSION))
.SILENT: bump
.PHONY: bump
bump: export GPG_TTY ?= $(shell tty)
bump:
	! git tag | grep "^$(BUMP_VERSION)$$"
	old="$$(bash dosh --version)"; \
	sed -e "/^VERSION=/s,$$old,$(BUMP_VERSION)," -i dosh; \
	sed -e "/^VERSION=/s,$$old,$(BUMP_VERSION)," -i support/cqfd; \
	sed -e "/^:man source:/s,$$old,$(BUMP_VERSION)," -i dosh.1.adoc; \
	sed -e "/^:man source:/s,$$old,$(BUMP_VERSION)," -i support/cqfd.1.adoc; \
	sed -e "/^:man source:/s,$$old,$(BUMP_VERSION)," -i support/cqfdrc.5.adoc; \
	sed -e "1idosh ($(BUMP_VERSION)) unstable; urgency=medium\n\n  * New release.\n\n -- $(shell git config user.name) <$(shell git config user.email)>  $(shell date --rfc-email)" -i debian/changelog; \
	sed -e "/^Version:/s,$$old,$(BUMP_VERSION)," -i dosh.spec; \
	sed -e "/%changelog/a* $(shell date "+%a %b %d %Y") $(shell git config user.name) <$(shell git config user.email)> - $(BUMP_VERSION)-1" -i dosh.spec; \
	sed -e "/^pkgver=/s,$$old,$(BUMP_VERSION)," -e "/^pkgrel=/s,=.*,=1," -i PKGBUILD; \
	sed -e "/^sha256sums=/s,[[:xdigit:]]\{64\,64\},SKIP," -i PKGBUILD; \
	sed -e "/^release = /s,'$$old','$(BUMP_VERSION)'," -i docs/readthedocs/source/conf.py; \
	sed -e "s,/releases/download/$$old/,/releases/download/$(BUMP_VERSION)/,g" \
	    -e "s,/refs/tags/$$old\.tar\.gz,/refs/tags/$(BUMP_VERSION).tar.gz,g" \
	    -e "s,dosh-$$old-1,dosh-$(BUMP_VERSION)-1,g" \
	    -e "s,dosh_$${old}_all,dosh_$(BUMP_VERSION)_all,g" \
	    -i README.md docs/readthedocs/source/install.rst docs/gh-pages/_pages/download.md
	"$${EDITOR:-vim}" -p debian/changelog dosh.spec
	git commit --gpg-sign dosh support/cqfd dosh.1.adoc support/cqfd.1.adoc support/cqfdrc.5.adoc debian/changelog dosh.spec PKGBUILD README.md CHANGELOG.md docs/readthedocs/source/conf.py docs/readthedocs/source/install.rst docs/gh-pages/_pages/download.md --message "dosh: version $(BUMP_VERSION)"
	git tag --sign --annotate --message "dosh-$(BUMP_VERSION)" "$(BUMP_VERSION)"
else
.SILENT: bump-major
.PHONY: bump-major
bump-major:
	old="$$(bash dosh --version)"; \
	new="$$(($${old%.*}+1))"; \
	$(MAKE) bump "BUMP_VERSION=$$new"

.SILENT: bump-minor
.PHONY: bump-minor
bump-minor:
	old="$$(bash dosh --version)"; \
	if [ "$${old%.*}" = "$$old" ]; then old="$$old.0"; fi; \
	new="$${old%.*}.$$(($${old##*.}+1))"; \
	$(MAKE) bump "BUMP_VERSION=$$new"

.SILENT: bump
.PHONY: bump
bump: bump-major
endif

.PHONY: commit-check
commit-check:
	git rebase -i -x "$(MAKE) check && $(MAKE) tests"

.PHONY: clean
clean:
	-$(MAKE) -C docs/readthedocs $@
	rm -f cqfd.1.gz cqfdrc.5.gz dosh.1.gz
	rm -f debian/files debian/debhelper-build-stamp debian/*.substvars \
	   -R debian/.debhelper/ debian/tmp/ \
	      debian/dosh/ debian/dosh-cqfd/
	rm -f src/*.tar.gz *.pkg.tar* \
	   -R src/dosh-*/ pkg/dosh-*/ dosh-git/
	rm -f rpmbuild/SPECS/*.spec rpmbuild/SRPMS/*.rpm \
	      rpmbuild/RPMS/*/*.rpm
	rm -f dosh--*.bottle.tar.gz
	rm -f dosh-demo.json dosh-demo-wsl.json

.PHONY: mrproper
mrproper: clean
	bash dosh --cache-directory $$PWD/cache --gc

.PHONY: maintainer-clean
maintainer-clean: mrproper
	rm -Rf cache/
	rm -f *.tar.gz
	rm -f rpmbuild/SOURCES/*.tar.gz
	rm -f bash-completion-cqfd bash-completion-cqfd-git

.PHONY: sh dash bash zsh
sh dash bash zsh: PATH := $(CURDIR):$(PATH)
sh dash bash zsh: .SHELLFLAGS := -c -i
sh dash bash zsh: SHELL := dosh
sh dash bash zsh:
	$@

%.1: %.1.adoc
	asciidoctor -b manpage -o $@ $<

%.5: %.5.adoc
	asciidoctor -b manpage -o $@ $<

%.gz: %
	gzip -c $< >$@

.PHONY: brew
brew: PATH:=$(CURDIR):$(PATH)
brew: SHELL=dosh
brew: export DOSH_DOCKERFILE=docker/brew/Dockerfile
brew:
	brew tap-new --no-git gportay/dosh && \
	cp Formula/dosh.rb "$$(brew --repository gportay/dosh)/Formula/dosh.rb" && \
	brew install --build-bottle gportay/dosh/dosh && \
	brew test gportay/dosh/dosh && \
	brew audit --strict gportay/dosh/dosh && \
	brew bottle gportay/dosh/dosh

.PHONY: deb
deb: PATH:=$(CURDIR):$(PATH)
deb: SHELL=dosh
deb: export DOSH_DOCKERFILE=docker/deb/Dockerfile
deb:
	dpkg-buildpackage -us -uc
	lintian ../dosh*.dsc ../dosh*.deb

.PHONY: pkg
pkg: PATH:=$(CURDIR):$(PATH)
pkg: SHELL=dosh
pkg: export DOSH_DOCKERFILE=docker/pkg/Dockerfile
pkg:
	makepkg --force --skipchecksums
	shellcheck --shell=bash --exclude=SC2034,SC2154,SC2164 PKGBUILD*
	namcap PKGBUILD* dosh*.pkg.tar*

.PHONY: rpm
rpm: PATH:=$(CURDIR):$(PATH)
rpm: SHELL=dosh
rpm: export DOSH_DOCKERFILE=docker/rpm/Dockerfile
rpm:
	cd ~/rpmbuild/SPECS
	rpmbuild --undefine=_disable_source_fetch --define='_dockerlibdir %{_exec_prefix}/lib/docker' -ba dosh.spec
	rpmlint ~/rpmbuild/SPECS/dosh.spec ~/rpmbuild/SRPMS/dosh*.rpm ~/rpmbuild/RPMS/dosh*.rpm

.PHONY: sources
sources: dosh-$(VERSION).tar.gz rpmbuild/SOURCES/$(VERSION).tar.gz

rpmbuild/SOURCES/$(VERSION).tar.gz:
rpmbuild/SOURCES/%.tar.gz: FORCE
	git archive --prefix dosh-$*/ --format tar.gz --output $@ HEAD

dosh-$(VERSION).tar.gz:
%.tar.gz: FORCE
	git archive --prefix $*/ --format tar.gz --output $@ HEAD

.PHONY: FORCE
FORCE:
