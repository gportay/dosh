# Docker Shell

[![Deploy Arch Linux package to GitHub Release](https://github.com/gportay/dosh/actions/workflows/pkg-package.yml/badge.svg)](https://github.com/gportay/dosh/actions/workflows/pkg-package.yml)
[![Deploy Debian package to GitHub Release](https://github.com/gportay/dosh/actions/workflows/deb-package.yml/badge.svg)](https://github.com/gportay/dosh/actions/workflows/deb-package.yml)
[![Deploy Homebrew bottle to GitHub Release](https://github.com/gportay/dosh/actions/workflows/brew-bottle.yml/badge.svg)](https://github.com/gportay/dosh/actions/workflows/brew-bottle.yml)
[![Deploy RPM package to GitHub Release](https://github.com/gportay/dosh/actions/workflows/rpm-package.yml/badge.svg)](https://github.com/gportay/dosh/actions/workflows/rpm-package.yml)
[![Makefile CI](https://github.com/gportay/dosh/actions/workflows/makefile.yml/badge.svg)](https://github.com/gportay/dosh/actions/workflows/makefile.yml)

[![Packaging status](https://repology.org/badge/vertical-allrepos/dosh.svg)](https://repology.org/project/dosh/versions)

## TL;DR;

[dosh][dosh(1)] is a bash script providing a shell CLI to *docker-run(1)*.

It runs a user shell in a container built from a Dockerfile, with the working
directory bind mounted.

In short, `dosh` does...

	docker run --rm [--tty] [--interactive] "--volume=$PWD:$PWD:rw" "--user=$USER" "--entrypoint=$SHELL" IMAGE [SHELL_ARGS]

... with a little more magic!

__Important__: [dosh][dosh(1)] reads the Dockerfile from the subdirectory
`docker/`, and it falls back to the current working directory for historical
reason. docker-build sends a lot of data to the Docker daemon depending on the
contents of the Dockerfile's parent directory. dosh does its best to limit the
context sent to the docker daemon by doing a very limited magic if the
Dockerfile contains ADD or COPY instructions to send local files. Consider
using subdirectory `docker/` to disable this very limited feature as dosh does
not fully implement a Dockerfile parser as defined in the [Dockerfile]
reference.

## NAME

[dosh][dosh(1)] - run a user shell in a container with working directory bind
mounted

## DESCRIPTION

[dosh(1)] is an _sh-compatible_ front-end for [docker] that runs commands in a
new container, using the current _user_, with the _working directory_ bind
mounted.

Commands are read either from the standard input, from a file, or from the
command line, using one of the standard shell invocations (i.e. options `-c`,
`-i`, `-s`, or no arguments).

## TUNING

### DEFAULT SHELL INTERPRETER

[dosh(1)] uses `/bin/sh` as the default interpreter, as it is the only shell
reliably available. The interpreter can be set with the option `--shell SHELL`,
but it then needs to be set on every call to *dosh*.

	dosh --shell /bin/bash

Instead, the default interpreter can be set using the `DOSHELL` environment
variable. When this variable is exported, there is no need to override the shell
interpreter on the command line.

Add the following two lines to the shell `~/.profile` to tell *dosh* to use
`/bin/bash` as the shell interpreter.

	DOSHELL="/bin/bash"
	export DOSHELL

### MANAGE DOSH AS A NON-ROOT USER

[dosh(1)] relies on the setup of Docker. See its documentation to run Docker as
[non-root-user].

If the user does not have permission to send the context to the Docker daemon,
running [dosh(1)] with `sudo` is not recommended. Instead, consider using the
option `--sudo`, as it only runs the `docker` commands with superuser
privileges.

On Linux, if you are not a member of the `docker` group, consider running `dosh`
as below:

	dosh --sudo

### DOCKER EXTRA OPTIONS

Every [docker(1)][docker] command performed in [dosh(1)] can be customized by
passing extra arguments through its corresponding **DOSH_DOCKER_xxx_EXTRA_OPTS**
environment variable. **xxx** represents one of the *docker* commands used in
*dosh* (*build*, *rmi*, *run*, *exec*, *attach*, *kill* and *rm*).

_Note:_ Only `DOSH_DOCKER_RUN_EXTRA_OPTS` is relevant for interactive usage.

As an example, consider mapping extra personal *dot-files* to feel at home in
the container.

Adding the following two lines to the shell `~/.profile` automatically binds
the `~/.ssh` directory to the container.

	DOSH_DOCKER_RUN_EXTRA_OPTS="--volume $HOME/.ssh:$HOME/.ssh"
	export DOSH_DOCKER_RUN_EXTRA_OPTS

### INITIALIZATION FILES

[dosh(1)] reads and executes commands from initialization files when it is
invoked.

Unlike the standard shells, [dosh(1)] uses files from *personal* and *local*
locations instead of files from *system* and *personal* locations. The *system*
initialization file is replaced by a *local* file, and that *local* file is run
after the *personal* file.

In short, the *personal* file `~/.dosh_profile` is read first, and the *local*
file `./doshrc` is read next. The former is hidden to avoid polluting the
*personal* directory (like `.profile`, `.bash_profile`, `.bashrc`...) while the
latter is not (like `Makefile`, `Dockerfile`...).

The shell initialization files (`.profile`, `.bash_profile`, `.bashrc`...) are
read by the host shell. The *dosh*-specific [environment-variables] are string
variables, and they have to be exported to be part of the environment of the
*dosh(1)* sub-process.

Both *dosh* initialization files aim to override the *dosh*-specific variables.
The extra options [environment-variables] are converted to *bash(1)* arrays
before the initialization files are read by *dosh(1)*. They have to remain
*bash(1)* arrays.

### SHELL PROFILE EXAMPLES

Here are some examples of code to copy/paste in the `~/.profile`.

They significantly improve the *dosh* experience.

#### REUSE SAME SHELL INTERPRETER

This tells *dosh* to use the same shell interpreter as the one currently in use.

	# Not sh?
	if [ "$SHELL" != "/bin/sh" ]
	then
		export DOSHELL="$SHELL"
	fi

_Important:_ Be aware that when the shell interpreter is not installed in the
container, *dosh* ends with the following error:

	docker: Error response from daemon: oci runtime error: container_linux.go:265: starting container process caused "exec: \"/bin/zsh\": stat /bin/zsh: no such file or directory".

#### EXPORT ENVIRONMENT

The following lines export some useful environment variables to the container.

	# Export some environment variables
	for env in TERM EDITOR
	do
		printenv "$env" >/dev/null || continue
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --env $env"
	done

#### MAP DOT-FILES

The following lines map some useful *dot-files* to the container.

	# Map some home dot-files
	for vol in $HOME/.config $HOME/.local $HOME/.profile
	do
		[ -e "$vol" ] || continue
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $vol:$vol"
	done

	# Map extra home dot-files
	for vol in $HOME/.inputrc $HOME/.gnupg $HOME/.screenrc
	do
		[ -e "$vol" ] || continue
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $vol:$vol"
	done

*bash(1)* invocation files are a *must-have* to feel at home.

	# Map bash dot-files
	for vol in $HOME/.bash{_profile,rc,login,logout}
	do
		[ -e "$vol" ] || continue
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $vol:$vol"
	done

*zsh(1)* too.

	# Map zsh dot-files
	zdotdir="${ZDOTDIR:-$HOME}"
	for vol in $zdotdir/.zshenv $zdotdir/.zprofile $zdotdir/.zshrc $HOME/.zlogin $HOME/.zlogout
	do
		[ -e "$vol" ] || continue
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $vol:$vol"
	done

#### SSH HANDLING

For a better experience with *SSH*, consider the following lines.

	# Map and export ssh things?
	if [ -d "$HOME/.ssh" ]
	then
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $HOME/.ssh:$HOME/.ssh"
	fi
	if [ -n "$SSH_AUTH_SOCK" ]
	then
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --env SSH_AUTH_SOCK"
		DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $SSH_AUTH_SOCK:$SSH_AUTH_SOCK"
	fi

#### X

To enable *X* in docker, consider the following lines.

	# Map and export X things?
	if [ -n "$DISPLAY" ]
	then
		for env in DISPLAY XAUTHORITY XSOCK
		do
			printenv "$env" >/dev/null || continue
			DOSH_DOCKER_RUN_EXTRA_OPTS+=" --env $env"
		done
		dotxauthority="${XAUTHORITY:-$HOME/.Xauthority}"
		if [ -e "$dotxauthority" ]
		then
			DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $dotxauthority:$HOME/.Xauthority"
		fi
		unset dotxauthority
		xsock="${XSOCK:-/tmp/.X11-unix}"
		if [ -e "$xsock" ]
		then
			DOSH_DOCKER_RUN_EXTRA_OPTS+=" --volume $xsock:/tmp/.X11-unix:ro"
		fi
		unset xsock
	fi

_Note_: To enable *X* through *SSH*, have a look at the excellent post by
Jean-Tiare Le Bigot on his blog [yadutaf].

#### MAKE THE PROMPT SLIGHTLY DIFFERENT

Colorize the prompt in the container differently to distinguish *dosh*
sessions.

	# In dosh?
	if [ -z "$DOSHLVL" ]
	then
		return
	fi

	# Colorize prompt color differently
	PS1="${PS1//32/33}"
	PROMPT="${PROMPT//blue/green}"

_Note_: Put these lines at the end of the file.

Lines after the if statement only apply in the container.

## DOSH-IN-DOSH

[dosh] allows nested dosh containers using the option `--dind`.

A [dosh] container runs a shell as its entrypoint, and it cannot start the
docker daemon. Instead, [dosh] bind mounts itself and the docker daemon socket
into the containers, in cascade, so the docker clients in the containers
communicate directly with the docker daemon of the host.

The name of the dosh-in-dosh option `--dind` is misleading: it runs the docker
client in the _docker-outside-of-docker_ mode (aka dood), and not in the
_docker-in-docker_ mode (aka dind) as the option name suggests.

## USE PODMAN

[podman] is a daemonless alternative to [docker] providing the same command
line interface, and it can replace [docker] without any trouble.

Add the following two lines to the shell `~/.profile` to tell *dosh* to use
`/usr/bin/podman` to run `docker` commands:

	DOSH_DOCKER="/usr/bin/podman"
	export DOSH_DOCKER

Also, disable the context using the option `--no-auto-context`.

Additionally, for rootless containers, consider adding the following two extra
run options to map the host UID and GIDs to the container and run it inside a
user namespace.

Add either the following line to the shell `~/.profile`:

	DOSH_DOCKER_RUN_EXTRA_OPTS="--userns keep-id --group-add keep-groups"

Or the following line to the dosh `~/.dosh_profile`:

	DOSH_DOCKER_RUN_EXTRA_OPTS+=(--userns keep-id --group-add keep-groups)

Alternatively, use the convenient wrapper script [posh](support/posh) to run
[dosh] using [podman] underneath without touching the shell and *dosh* files.

## USE NERDCTL

[nerdctl] is a [docker]-compatible command line for [containerd] providing the
same command line interface, and it can replace [docker] as well.

Add the following two lines to the shell `~/.profile` to tell *dosh* to use
`/usr/bin/nerdctl` to run `docker` commands:

	DOSH_DOCKER="/usr/bin/nerdctl"
	export DOSH_DOCKER

Also, disable the context using the option `--no-auto-context`.

_Note_: [nerdctl] builds the images using [BuildKit]; its daemon `buildkitd`
must be running. For rootless containers, install it using the command
`containerd-rootless-setuptool.sh install-buildkit`.

Alternatively, use the convenient wrapper script [nsh](support/nsh) to run
[dosh] using [nerdctl] underneath without touching the shell and *dosh* files.

## USE CROSS PLATFORM

[dosh(1)] builds and runs images for another [platform][multi-platform] if the
option `--platform` is set to a target different from the host platform
(`linux/amd64`, `linux/arm64`...).

	$ dosh -c "uname -m"
	x86_64

	$ dosh --platform linux/arm64 -c "uname -m"
	WARNING: The requested image's platform (linux/arm64) does not match the detected host platform (linux/amd64/v3) and no specific platform was requested
	aarch64

Alternatively, use the specific platform helper scripts (`linux-amd64-dosh`,
`linux-arm64-dosh`) to run [dosh] using the platform prefixed in the executable
filename.

	$ linux-arm64-dosh -c "uname -m"
	WARNING: The requested image's platform (linux/arm64) does not match the detected host platform (linux/amd64/v3) and no specific platform was requested
	aarch64

## USE AS INTERPRETER FOR SHELL SCRIPTS

[dosh(1)] can be used as an interpreter for shell scripts.

According to [execve(2)]:

> Interpreter scripts
>
> An interpreter script is a text file that has execute permission enabled and
> whose first line is of the form:
>
>	#!interpreter [optional-arg]
>
> The interpreter must be a valid pathname for an executable file.
>
> If the pathname argument of execve() specifies an interpreter script, then
> interpreter will be invoked with the following arguments:
>
>	interpreter [optional-arg] pathname arg...
>
> where pathname is the pathname of the file specified as the first argument of
> execve(), and arg... is the series of words pointed to by the argv argument
> of execve(), starting at argv[1]. Note that there is no way to get the
> argv[0] that was passed to the execve() call.
>
> For portable use, optional-arg should either be absent, or be specified as a
> single word (i.e., it should not contain white space); see NOTES below.
>
> Since Linux 2.6.28, the kernel permits the interpreter of a script to itself
> be a script. This permission is recursive, up to a limit of four recursions,
> so that the interpreter may be a script which is interpreted by a script, and
> so on.
>
> Notes
>
> Linux ignores the set-user-ID and set-group-ID bits on scripts.
>
> A maximum line length of 127 characters is allowed for the first line in a #!
> executable shell script.
>
> The semantics of the optional-arg argument of an interpreter script vary
> across implementations. On Linux, the entire string following the interpreter
> name is passed as a single argument to the interpreter, and this string can
> include white space. However, behavior differs on some other systems. Some
> systems use the first white space to terminate optional-arg. On some systems,
> an interpreter script can have multiple arguments, and white spaces in
> optional-arg are used to delimit the arguments.

A typical shebang to run a shell script via *dosh* is `#!/usr/bin/dosh`.

However, the absolute path to *dosh* is unpredictable since it may be installed
in `/bin`, `/usr/bin`, `/usr/local/bin`, in the user home `~/.local/bin`, or
even in `/opt`.

Therefore, the most appropriate shebang to run *dosh* is `#!/usr/bin/env dosh`.

Additionally, consider using the [env(1)] split option `-S` (since [coreutils
8.30]) when passing *dosh* arguments, such as `#!/usr/bin/env -S dosh --home`.

_Important_: *dosh* warns and splits the list of arguments itself when using the
absolute path (i.e. `#!/usr/bin/dosh --dockerfile docker/Dockerfile`) instead
of *env* and its split option (i.e. `#!/usr/bin/env -S dosh --dockerfile
docker/Dockerfile`). This feature is not portable; it is deprecated since
version 7 and is scheduled for removal in a future release. Consider moving the
shebang to [env(1)] and its `-S` option, available since mid-[2018][coreutils
8.30].

## REQUIREMENTS

[dosh(1)] is a [bash] script; it requires *bash(1)* 4.2 or later on the host.

_Note_: macOS comes with *bash(1)* 3.2; install a later version using one of
the third-party package managers Homebrew or MacPorts:

	$ brew install bash
	$ sudo port install bash

_Note_: The shell interpreter run in the container does not need to be
*bash(1)*; it defaults to `/bin/sh` (see [DEFAULT SHELL INTERPRETER]).

## DOCUMENTATION

Build the documentation using *make(1)*:

	$ make html
	make -C docs/readthedocs html
	make: Entering directory '/home/gportay/src/dosh/docs/readthedocs'
	Running Sphinx v8.2.3
	loading translations [en]... done
	making output directory... done
	building [mo]: targets for 0 po files that are out of date
	writing output... 
	building [html]: targets for 12 source files that are out of date
	updating environment: [new config] 12 added, 0 changed, 0 removed
	reading sources... [  8%] building
	reading sources... [ 17%] contributing
	reading sources... [ 25%] copyright
	reading sources... [ 33%] cross-platform
	reading sources... [ 42%] index
	reading sources... [ 50%] install
	reading sources... [ 58%] interpreter
	reading sources... [ 67%] links
	reading sources... [ 75%] overview
	reading sources... [ 83%] podman
	reading sources... [ 92%] requirements
	reading sources... [100%] tuning
	
	looking for now-outdated files... none found
	pickling environment... done
	checking consistency... done
	preparing documents... done
	copying assets... 
	copying static files... 
	Writing evaluated template result to /home/gportay/src/dosh/docs/readthedocs/build/html/_static/language_data.js
	Writing evaluated template result to /home/gportay/src/dosh/docs/readthedocs/build/html/_static/basic.css
	Writing evaluated template result to /home/gportay/src/dosh/docs/readthedocs/build/html/_static/documentation_options.js
	Writing evaluated template result to /home/gportay/src/dosh/docs/readthedocs/build/html/_static/js/versions.js
	copying static files: done
	copying extra files... 
	copying extra files: done
	copying assets: done
	writing output... [  8%] building
	writing output... [ 17%] contributing
	writing output... [ 25%] copyright
	writing output... [ 33%] cross-platform
	writing output... [ 42%] index
	writing output... [ 50%] install
	writing output... [ 58%] interpreter
	writing output... [ 67%] links
	writing output... [ 75%] overview
	writing output... [ 83%] podman
	writing output... [ 92%] requirements
	writing output... [100%] tuning
	
	generating indices... genindex done
	writing additional pages... search done
	dumping search index in English (code: en)... done
	dumping object inventory... done
	build succeeded.
	
	The HTML pages are in build/html.
	make: Leaving directory '/home/gportay/src/dosh/docs/readthedocs'

## MANUAL PAGES

Build the manual pages using *make(1)*:

	$ make man
	asciidoctor -b manpage -o cqfd.1 support/cqfd.1.adoc
	gzip -c cqfd.1 >cqfd.1.gz
	asciidoctor -b manpage -o cqfdrc.5 support/cqfdrc.5.adoc
	gzip -c cqfdrc.5 >cqfdrc.5.gz
	asciidoctor -b manpage -o dosh.1 dosh.1.adoc
	gzip -c dosh.1 >dosh.1.gz
	rm cqfd.1 dosh.1 cqfdrc.5

## INSTALL

### FROM PACKAGES

#### ARCH LINUX DERIVATIVES

First, download the package:

	$ curl -LO https://github.com/gportay/dosh/releases/download/9/dosh-9-1-any.pkg.tar.zst

Then, install it using the package manager:

	$ sudo pacman -U ./dosh-9-1-any.pkg.tar.zst

_Note_: Uninstall it using the package manager:

	$ sudo pacman -R dosh

#### DEBIAN DERIVATIVES

First, download the package:

	$ curl -LO https://github.com/gportay/dosh/releases/download/9/dosh_9_all.deb

Then, install it using the package manager:

	$ sudo dpkg -i ./dosh_9_all.deb

_Note_: Uninstall it using the package manager:

	$ sudo dpkg -r dosh

#### RPM DERIVATIVES

First, download the package:

	$ curl -LO https://github.com/gportay/dosh/releases/download/9/dosh-9-1.noarch.rpm

Then, install it using the package manager:

	$ sudo dnf install ./dosh-9-1.noarch.rpm

_Note_: Uninstall it using the package manager:

	$ sudo dnf remove dosh

#### HOMEBREW

First, download the package of your platform:

	$ curl -LO https://github.com/gportay/dosh/releases/download/9/dosh-9.arm64_tahoe.bottle.tar.gz
	$ curl -LO https://github.com/gportay/dosh/releases/download/9/dosh-9.x86_64_linux.bottle.tar.gz

Then, install it using the third-party package manager:

	$ brew install ./dosh-9.*.bottle.tar.gz

_Note_: The package for macOS requires macOS 26 or later on Apple Silicon;
Homebrew does not support macOS on Intel anymore.

Or, add the repository as a tap:

	$ brew tap gportay/dosh https://github.com/gportay/dosh

Then, install it using the third-party package manager:

	$ brew install gportay/dosh/dosh

_Note_: Uninstall it using the third-party package manager:

	$ brew uninstall dosh

### SOURCES

Run one of the following commands to install *dosh(1)*.

To your home directory:

	$ make user-install

Or, to your system:

	$ sudo make install

The traditional variables *DESTDIR* and *PREFIX* can be overridden:

	$ sudo make install PREFIX=/opt/dosh

Or:

	$ make install DESTDIR=$PWD/pkg PREFIX=/usr

## LINKS

Check out the [man-pages][dosh(1)] and its [examples].

Also, here is an extra example that builds the documentation:

	$ mkdir docker
	$ echo "FROM ubuntu" >docker/Dockerfile
	$ echo "RUN apt-get update && apt-get install -y asciidoctor" >>docker/Dockerfile

	$ cat docker/Dockerfile
	FROM ubuntu
	RUN apt-get update && apt-get install -y asciidoctor

	$ dosh -c "asciidoctor -b manpage -o - dosh.1.adoc | gzip -c - >dosh.1.gz"
	#0 building with "default" instance using docker driver
	...

	$ man ./dosh.1.gz

Enjoy!

## PATCHES

Submit patches at *https://github.com/gportay/dosh/pulls*

## BUGS

Report bugs at *https://github.com/gportay/dosh/issues*

## AUTHOR

Written by Gaël PORTAY *gael.portay@gmail.com*

## COPYRIGHT

Copyright 2017-2020,2023-2026 Gaël PORTAY

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU Lesser General Public License as published by the Free
Software Foundation, either version 2.1 of the License, or (at your option) any
later version.

[BuildKit]: https://github.com/moby/buildkit
[DEFAULT SHELL INTERPRETER]: #default-shell-interpreter
[Dockerfile]: https://docs.docker.com/reference/dockerfile
[bash]: https://www.gnu.org/software/bash/
[containerd]: https://github.com/containerd/containerd
[coreutils 8.30]: https://github.com/coreutils/coreutils/commit/668306ed86c8c79b0af0db8b9c882654ebb66db2
[docker]: https://github.com/docker/docker
[dosh(1)]: dosh.1.adoc
[dosh]: dosh
[env(1)]: https://linux.die.net/man/1/env
[environment-variables]: https://github.com/gportay/dosh/blob/master/dosh.1.adoc#environment-variables
[examples]: dosh.1.adoc#examples
[execve(2)]: https://linux.die.net/man/2/execve
[multi-platform]: https://docs.docker.com/build/building/multi-platform/
[nerdctl]: https://github.com/containerd/nerdctl
[non-root-user]: https://docs.docker.com/install/linux/linux-postinstall/#manage-docker-as-a-non-root-user
[podman]: https://github.com/containers/podman
[nsh]: support/nsh
[posh]: support/posh
[yadutaf]: https://blog.yadutaf.fr/2017/09/10/running-a-graphical-app-in-a-docker-container-on-a-remote-server/
