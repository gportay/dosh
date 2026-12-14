#!/usr/bin/env bash
#
# Copyright 2017-2020,2023-2026 Gaël PORTAY
#
# SPDX-License-Identifier: LGPL-2.1-or-later
#

set -e
set -o pipefail

run() {
	lineno="${BASH_LINENO[0]}"
	test="$*"
	echo -e "\e[1mRunning $test...\e[0m"
}

ok() {
	ok=$((ok+1))
	echo -e "\e[1m$test: \e[32m[OK]\e[0m"
}

ko() {
	ko=$((ko+1))
	echo -e "\e[1m$test: \e[31m[KO]\e[0m"
	reports+=("$test at line \e[1m$lineno \e[31mhas failed\e[0m!")
	if [[ $EXIT_ON_ERROR ]]
	then
		exit 1
	fi
}

fix() {
	fix=$((fix+1))
	echo -e "\e[1m$test: \e[34m[FIX]\e[0m"
	reports+=("$test at line \e[1m$lineno is \e[34mfixed\e[0m!")
}

bug() {
	bug=$((bug+1))
	echo -e "\e[1m$test: \e[33m[BUG]\e[0m"
	reports+=("$test at line \e[1m$lineno is \e[33mbugged\e[0m!")
}

result() {
	exitcode="$?"
	trap - 0

	echo -e "\e[1mTest report:\e[0m"
	for report in "${reports[@]}"
	do
		echo -e "$report" >&2
	done

	if [[ $ok ]]
	then
		echo -e "\e[1m\e[32m$ok test(s) succeed!\e[0m"
	fi

	if [[ $fix ]]
	then
		echo -e "\e[1m\e[34m$fix test(s) fixed!\e[0m" >&2
	fi

	if [[ $bug ]]
	then
		echo -e "\e[1mWarning: \e[33m$bug test(s) bug!\e[0m" >&2
	fi

	if [[ $ko ]]
	then
		echo -e "\e[1mError: \e[31m$ko test(s) failed!\e[0m" >&2
	fi

	if [[ $exitcode -ne 0 ]] && [[ $ko ]]
	then
		echo -e "\e[1;31mExited!\e[0m" >&2
	elif [[ $exitcode -eq 0 ]] && [[ $ko ]]
	then
		exit 1
	fi

	exit "$exitcode"
}

XDG_CACHE_HOME="$PWD/cache"
export XDG_CACHE_HOME

PATH="$PWD:$PATH"
trap result 0 SIGINT

export -n DOSH_DOCKER
export -n DOSH_DOCKER_HOST
export -n DOSH_PLATFORM
export -n DOSHELL
export -n DOSHRC
export -n DOSH_DOCKERFILE
export -n DOSH_DOCKER_ATTACH_EXTRA_OPTS
export -n DOSH_DOCKER_BUILD_EXTRA_OPTS
export -n DOSH_DOCKER_EXEC_EXTRA_OPTS
export -n DOSH_DOCKER_KILL_EXTRA_OPTS
export -n DOSH_DOCKER_RM_EXTRA_OPTS
export -n DOSH_DOCKER_RMI_EXTRA_OPTS
export -n DOSH_DOCKER_RUN_EXTRA_OPTS
export -n DOSH_NOBUILD

no_doshprofile=1
no_doshrc=1

export no_doshprofile
export no_doshrc

docker=("${DOCKER:-docker}")
DOSH_DOCKER="${docker[*]}"
export DOSH_DOCKER

if ! grep -q -w docker < <(groups)
then
	docker=(sudo "${docker[@]}")
	sudo=1

	export sudo
fi

native_machine=x86_64
cross_machine=aarch64
native_platform=linux/amd64
cross_platform=linux/arm64
if uname -m | grep -q aarch64
then
	native_machine=aarch64
	cross_machine=x86_64
	native_platform=linux/arm64
	cross_platform=linux/amd64
fi

rmi() {
	run "Test --rmi option"
	if   dosh --rmi && \
	   ! dosh --rmi
	then
		ok
	else
		ko
	fi
	echo

	run "Test --rmi option with --platform option ($native_platform = $native_machine)"
	if   dosh --rmi --platform "$native_platform" && \
	   ! dosh --rmi --platform "$native_platform"
	then
		ok
	else
		ko
	fi
	echo

	run "Test --rmi option with --platform option ($cross_platform = $cross_machine)"
	if   dosh --rmi --platform "$cross_platform" && \
	   ! dosh --rmi --platform "$cross_platform"
	then
		ok
	else
		ko
	fi
	echo

	run "Test --rmi option with --dockerfile option"
	if   dosh --rmi --dockerfile docker/tests/Dockerfile.fedora && \
	   ! dosh --rmi --dockerfile docker/tests/Dockerfile.fedora
	then
		ok
	else
		ko
	fi
	echo

	run "Test --rmi option with --dockerfile and empty --platform option"
	if   dosh --rmi --platform "" --dockerfile docker/tests/Dockerfile.user && \
	   ! dosh --rmi --platform "" --dockerfile docker/tests/Dockerfile.user
	then
		ok
	else
		ko
	fi
	echo

	run "Test --rmi option with --directory and --dockerfile option in a busybox based distro"
	if ( cd .. && dir="${OLDPWD##*/}" && \
	       dosh --rmi --directory "$dir" --dockerfile docker/tests/Dockerfile.alpine && \
	     ! dosh --rmi --directory "$dir" --dockerfile docker/tests/Dockerfile.alpine )
	then
		ok
	else
		ko
	fi
	echo

	rmdir "$XDG_CACHE_HOME/dosh/${docker[-1]}"
	rmdir "$XDG_CACHE_HOME/dosh"
	rmdir "$XDG_CACHE_HOME"
}

if [[ $DO_CLEANUP ]]
then
	trap - 0 SIGINT
	rmi
	exit
fi

run "Test with missing Dockerfile"
if ! dosh --dockerfile docker/tests/Dockerfile.missing -c "echo Oops"
then
	ok
else
	ko
fi
echo

run "Test option --help"
if dosh --help | tee /dev/stderr | \
   grep -q '^Usage: '
then
	ok
else
	ko
fi
echo

run "Test option --version"
if dosh --version | tee /dev/stderr | \
   grep -qE '^([0-9a-zA-Z]+)(\.[0-9a-zA-Z]+)*$'
then
	ok
else
	ko
fi
echo

run "Test option --dry-run"
if dosh --dry-run 2>&1 | tee /dev/stderr | \
   grep -q "${docker[*]} run --rm --init --env TINI_KILL_PROCESS_GROUP=1 --volume $PWD:$PWD:rw --user $UID:${GROUPS[0]} --env USER=$USER --env HOME=$HOME --interactive --workdir $PWD --env DOSHLVL=1 --entrypoint /bin/sh dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+"
then
	ok
else
	ko
fi
echo

run "Test option --verbose"
if dosh --verbose -c "true" 2>&1 >/dev/null | tee /dev/stderr | \
   grep -q "${docker[*]} run --rm --init --env TINI_KILL_PROCESS_GROUP=1 --volume $PWD:$PWD:rw --user $UID:${GROUPS[0]} --env USER=$USER --env HOME=$HOME --workdir $PWD --env DOSHLVL=1 --entrypoint /bin/sh dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+ -c true"
then
	ok
else
	ko
fi
echo

run "Test option --build-only"
if dosh --build-only -c "exit 1"
then
	ok
else
	ko
fi
echo

run "Test option --build"
if dosh --build --verbose -c "true" 2>&1 | tee /dev/stderr | \
   grep ' FROM [0-9a-zA-Z./]*ubuntu:22.04'
then
	ok
else
	ko
fi
echo

run "Test option --rebuild"
if dosh --rebuild --verbose -c "true" 2>&1 | tee /dev/stderr | \
   grep ' FROM [0-9a-zA-Z./]*ubuntu:22.04'
then
	ok
else
	ko
fi
echo

run "Test warning if the image is built by a former version of dosh"
if DOSH_DOCKER_BUILD_EXTRA_OPTS="--label dosh.version=0" \
   dosh --rebuild -c "true" 2>&1 | tee /dev/stderr | \
   grep -q "^Warning: dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+: Image built by a former version of dosh\.$"
then
	ok
else
	ko
fi
echo

run "Test no warning if the image is built by the current version of dosh"
if dosh --rebuild -c "true" && \
   ! dosh -c "true" 2>&1 | tee /dev/stderr | \
   grep -q "^Warning: .*: Image built by a former version of dosh\.$"
then
	ok
else
	ko
fi
echo

run "Test DOSH_NOBUILD environment variable"
if ! DOSH_NOBUILD=1 dosh --build --verbose -c "true" 2>&1 | tee /dev/stderr | \
   grep ' FROM [0-9a-zA-Z./]*ubuntu:22.04'
then
	ok
else
	ko
fi
echo

run "Test option --no-cache"
if ! dosh --dockerfile docker/tests/Dockerfile.ubuntu --rebuild --no-cache -c "true" 2>&1 | tee /dev/stderr | \
   grep '^ => CACHED [\w/\w] '
then
	ok
else
	ko
fi
echo

run "Test with a binary argument"
if ! dosh echo "one" "two" "three"
then
	ok
else
	ko
fi
echo

run "Test option -c without command"
if ! dosh -c
then
	ok
else
	ko
fi
echo

run "Test option -c with empty command"
if          dosh -c '' | tee /dev/stderr | \
   diff - <(sh   -c '' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option -c with commands"
if          dosh -c 'whoami; echo "$#" "$@"' | tee /dev/stderr | \
   diff - <(sh   -c 'whoami; echo "$#" "$@"' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option -c with commands and arguments"
if          dosh -c 'whoami; echo "$#" "$@"' 'unused' 'one' 'two' | tee /dev/stderr | \
   diff - <(sh   -c 'whoami; echo "$#" "$@"' 'unused' 'one' 'two' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option -s without arguments"
if          echo 'whoami; echo "$#" "$@"' | dosh -s | tee /dev/stderr | \
   diff - <(echo 'whoami; echo "$#" "$@"' | sh   -s | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option -s one two three"
if          echo 'whoami; echo "$#" "$@"' | dosh -s "one" "two" "three" | tee /dev/stderr | \
   diff - <(echo 'whoami; echo "$#" "$@"' | sh   -s "one" "two" "three" | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option -s one\ +\ two three"
if          echo 'whoami; echo "$#" "$@"' | dosh -s one\ +\ two three | tee /dev/stderr | \
   diff - <(echo 'whoami; echo "$#" "$@"' | sh   -s one\ +\ two three | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option -s \"one + two\" three"
if          echo 'whoami; echo "$#" "$@"' | dosh -s "one + two" "three" | tee /dev/stderr | \
   diff - <(echo 'whoami; echo "$#" "$@"' | sh   -s "one + two" "three" | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option --sudo"
if DOSH_SUDO="echo sudo" dosh --sudo | tee /dev/stderr | \
   grep -q "sudo ${docker[-1]} run --rm --init --env TINI_KILL_PROCESS_GROUP=1 --volume $PWD:$PWD:rw --user $UID:${GROUPS[0]} --env USER=$USER --env HOME=$HOME --interactive --workdir $PWD --env DOSHLVL=1 --entrypoint /bin/sh dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+"
then
	ok
else
	ko
fi
echo

run "Test option --root"
if                      dosh --root -c 'whoami' | tee /dev/stderr | \
   diff - <(fakeroot -- sh          -c 'whoami' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option --dind"
if dosh --shell /bin/dosh --dind -c 'echo "DOSHLVL=$DOSHLVL"' | tee /dev/stderr | \
   grep -q 'DOSHLVL=2'
then
	ok
else
	ko
fi

run "Test option --dind with parent directory (relative path)"
if bash dosh --directory .. --dockerfile "$PWD/docker/Dockerfile" --shell /bin/dosh --dind -c 'echo "DOSHLVL=$DOSHLVL"' | tee /dev/stderr | \
   grep -q 'DOSHLVL=2'
then
	ok
else
	ko
fi

run "Test option --groups"
if          echo 'echo ${GROUPS[@]}' | dosh --shell /bin/bash --groups -s | tee /dev/stderr | \
   diff - <(echo 'echo ${GROUPS[@]}' | bash                            -s | tee /dev/stderr )
then
	ok
else
	ko
fi

run "Test DOSH_GROUPS environment variable"
if          echo 'echo ${GROUPS[@]}' | DOSH_GROUPS=1 dosh --shell /bin/bash -s | tee /dev/stderr | \
   diff - <(echo 'echo ${GROUPS[@]}' | bash                                 -s | tee /dev/stderr )
then
	ok
else
	ko
fi

run "Test option -c"
if dosh -c "cat /etc/os*release" | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Ubuntu 22.04[.0-9]* LTS"'
then
	ok
else
	ko
fi
echo

run "Test \$DOSH_DOCKERFILE"
if DOSH_DOCKERFILE=docker/tests/Dockerfile.fedora \
   dosh -c "cat /etc/os*release" | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Fedora 29 (Container Image)"'
then
	ok
else
	ko
fi
echo

run "Test option --dockerfile"
if dosh --dockerfile docker/tests/Dockerfile.fedora -c "cat /etc/os*release" | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Fedora 29 (Container Image)"'
then
	ok
else
	ko
fi
echo

run "Test native platform with DOSH_PLATFORM ($native_platform = $native_machine)"
if DOSH_PLATFORM="$native_platform" dosh -c "uname -m" | tee /dev/stderr | \
   grep -q "^$native_machine$"
then
	ok
else
	ko
fi
echo

run "Test cross platform with DOSH_PLATFORM ($cross_platform = $cross_machine)"
if DOSH_PLATFORM="$cross_platform" dosh -c "uname -m" | tee /dev/stderr | \
   grep -q "^$cross_machine$"
then
	ok
else
	ko
fi
echo

run "Test native platform without option --platform ($native_platform = $native_machine)"
if dosh -c "uname -m" | tee /dev/stderr | \
   grep -q "^$native_machine$"
then
	ok
else
	ko
fi

run "Test native platform with option --platform ($native_platform = $native_machine)"
if dosh --platform "$native_platform" -c "uname -m" | tee /dev/stderr | \
   grep -q "^$native_machine$"
then
	ok
else
	ko
fi
echo

run "Test cross platform with option --platform ($cross_platform = $cross_machine)"
if dosh --platform "$cross_platform" -c "uname -m" | tee /dev/stderr | \
   grep -q "^$cross_machine$"
then
	ok
else
	ko
fi
echo

run "Test cross platform helper scripts"
if linux-amd64-dosh -c "uname -m" | tee /dev/stderr | \
   grep -q "^x86_64$" && \
   linux-arm64-dosh -c "uname -m" | tee /dev/stderr | \
   grep -q "^aarch64$"
then
	ok
else
	ko
fi
echo

run "Test option --context"
tar cf context.tar docker/Dockerfile dosh bash-completion support/* examples/*
if dosh --build --context context.tar -c "cat /etc/os*release" | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Ubuntu 22.04[.0-9]* LTS"'
then
	ok
else
	ko
fi
echo
rm context.tar

run "Test option --context with --dockerfile"
tar cf context.tar docker/tests/Dockerfile.fedora
if dosh --build --dockerfile docker/tests/Dockerfile.fedora --context context.tar -c "cat /etc/os*release" | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Fedora 29 (Container Image)"'
then
	ok
else
	ko
fi
echo
rm context.tar

run "Test option --no-auto-context"
if dosh --build --dockerfile docker/tests/Dockerfile.context --no-auto-context -c "true" 2>&1 | tee /dev/stderr | \
   grep '^Info: ADD or COPY instructions sends build context to daemon.$'
then
	ok
else
	ko
fi
echo

run "Test ENTRYPOINT info log"
if dosh --rebuild -c "true" 2>&1 | tee /dev/stderr | \
   grep '^Info: ENTRYPOINT is overridden by dosh.$'
then
	ok
else
	ko
fi
echo

run "Test option --rc with single file"
if dosh --rc foo.rc -c 'echo $FOO' | tee /dev/stderr | \
   grep -q '^foo$'
then
	ok
else
	ko
fi
echo

run "Test option --rc with two files"
if dosh --rc foo.rc,bar.rc -c 'echo $FOO:$BAR' | tee /dev/stderr | \
   grep -q '^foo:bar$'
then
	ok
else
	ko
fi
echo

run "Test option --rc twice"
if dosh --rc foo.rc,bar.rc --rc baz.rc -c 'echo $FOO:$BAR:$BAZ' | tee /dev/stderr | \
   grep -q '^foo:bar:baz$'
then
	ok
else
	ko
fi
echo

run "Test DOSHRC environment variable with single file"
if DOSHRC=foo.rc dosh -c 'echo $FOO' | tee /dev/stderr | \
   grep -q '^foo$'
then
	ok
else
	ko
fi
echo

run "Test DOSHRC environment variable with two files"
if DOSHRC="foo.rc,bar.rc" dosh -c 'echo $FOO:$BAR' | tee /dev/stderr | \
   grep -q '^foo:bar$'
then
	ok
else
	ko
fi
echo

run "Test option --rc and DOSHRC environment variable"
if DOSHRC="foo.rc" dosh --rc bar.rc -c 'echo $FOO:$BAR' | tee /dev/stderr | \
   grep -q '^foo:bar$'
then
	ok
else
	ko
fi
echo

run "Test option --rc and DOSHRC environment variable with multiples files"
if DOSHRC="foo.rc,bar.rc" dosh --rc baz.rc,quux.rc -c 'echo $FOO:$BAR:$BAZ:$QUUX' | tee /dev/stderr | \
   grep -q '^foo:bar:baz:quux$'
then
	ok
else
	ko
fi
echo

run "Test option --working-directory with current directory (relative path)"
if ( dosh --working-directory . -c "pwd" | tee /dev/stderr | \
     grep -q "^$PWD$" )
then
	ok
else
	ko
fi
echo

run "Test option --working-directory with parent directory (relative path)"
if ( dosh --working-directory .. -c "pwd" | tee /dev/stderr | \
     grep -q "^${PWD%/*}$" )
then
	ok
else
	ko
fi
echo

run "Test option --working-directory with root directory (absolute path)"
if ( dosh --working-directory / -c "pwd" | tee /dev/stderr | \
     grep -q '^/$' )
then
	ok
else
	ko
fi
echo

run "Test option --working-directory with home directory (absolute path)"
if ( dosh --working-directory "$HOME" -c "pwd" | tee /dev/stderr | \
     grep -q "^$HOME$" )
then
	ok
else
	ko
fi
echo

run "Test option --working-directory with unexistent directory"
if ( dosh --working-directory "/opt/dosh" -c "pwd" | tee /dev/stderr | \
     grep -q "^/opt/dosh$" )
then
	ok
else
	ko
fi
echo

run "Test option --directory with relative path"
if ( cd .. && dir="${OLDPWD##*/}" && \
     dosh --directory "$dir" -c "cat /etc/os*release" | tee /dev/stderr | \
     grep -q 'PRETTY_NAME="Ubuntu 22.04[.0-9]* LTS"' )
then
	ok
else
	ko
fi
echo

run "Test option --directory with absolute path"
if ( cd /tmp && dir="$OLDPWD" && \
     dosh --directory "$dir" -c "cat /etc/os*release" | tee /dev/stderr | \
     grep -q 'PRETTY_NAME="Ubuntu 22.04[.0-9]* LTS"' )
then
	ok
else
	ko
fi
echo

run "Test option --home"
if          echo 'pwd; cd; pwd' | dosh --home -s | tee /dev/stderr | \
   diff - <(echo 'pwd; cd; pwd' | sh          -s | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option --parent"
if          echo 'pwd; cd ..; pwd' | dosh --parent -s | tee /dev/stderr | \
   diff - <(echo 'pwd; cd ..; pwd' | sh            -s | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test DOSH_MOUNT_OPTIONS environment variable"
if DOSH_MOUNT_OPTIONS=z dosh --dry-run 2>&1 | tee /dev/stderr | \
   grep -q "${docker[*]} run --rm --init --env TINI_KILL_PROCESS_GROUP=1 --volume $PWD:$PWD:z --user $UID:${GROUPS[0]} --env USER=$USER --env HOME=$HOME --interactive --workdir $PWD --env DOSHLVL=1 --entrypoint /bin/sh dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+"
then
	ok
else
	ko
fi
echo

run "Test DOSH_MOUNT_OPTIONS environment variable (run-time)"
if ! DOSH_MOUNT_OPTIONS=ro dosh -options ro -c "touch read-only" 2>&1 | tee /dev/stderr |
   grep -q "^touch: .*: Read-only file system\$"
then
	ok
else
	ko
fi
echo

run "Test option --mount-options"
if dosh --dry-run --mount-options Z 2>&1 | tee /dev/stderr | \
   grep -q "${docker[*]} run --rm --init --env TINI_KILL_PROCESS_GROUP=1 --volume $PWD:$PWD:Z --user $UID:${GROUPS[0]} --env USER=$USER --env HOME=$HOME --interactive --workdir $PWD --env DOSHLVL=1 --entrypoint /bin/sh dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+"
then
	ok
else
	ko
fi
echo

run "Test option --mount-options (run-time)"
if ! dosh --mount-options ro -c "touch read-only" 2>&1 | tee /dev/stderr |
   grep -q "^touch: .*: Read-only file system\$"
then
	ok
else
	ko
fi
echo

run "Test option --shell /bin/dash"
if          echo 'echo $0' | dosh --shell /bin/dash -s | tee /dev/stderr | \
   diff - <(echo '/bin/dash'                           | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test default shell"
if          echo 'echo $0' | dosh -s | tee /dev/stderr | \
   diff - <(echo '/bin/sh'           | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test shebang (dind and bash)"
if dosh --shell /bin/bash --dind -c 'examples/shebang.dosh' | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Ubuntu 22.04[.0-9]* LTS"'
then
	ok
else
	ko
fi
echo

run "Test shebang with arguments (dind and bash)"
if dosh --shell /bin/bash --dind -c 'examples/shebang-fedora.dosh' | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Fedora 29 (Container Image)"'
then
	ok
else
	ko
fi
echo

run "Test shebang using env"
if examples/shebang-env.dosh | tee /dev/stderr | \
   grep -q 'PRETTY_NAME="Fedora 29 (Container Image)"'
then
	ok
else
	ko
fi
echo

run "Test options --detach and --exec"
if container="$(dosh --detach)" && \
   dosh --exec "$container"  -c "hostname" | tee /dev/stderr | \
   diff - <(echo "${container:0:12}"       | tee /dev/stderr ) && \
   "${docker[@]}" rm -f "$container"       | tee /dev/stderr | \
   diff - <(echo "$container"              | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test option --exec without --working-directory"
if container="$(dosh --detach)" && \
   dosh --exec "$container"  -c 'pwd' | tee /dev/stderr | \
   diff - <(echo "$PWD"               | tee /dev/stderr ) && \
   "${docker[@]}" rm -f "$container"
then
	ok
else
	ko
fi
echo

run "Test options --exec and --working-directory with home directory"
if container="$(dosh --detach)" && \
   dosh --exec "$container" --working-directory "$HOME"  -c 'pwd' | tee /dev/stderr | \
   diff - <(echo "$HOME"                                          | tee /dev/stderr ) && \
   "${docker[@]}" rm -f "$container"
then
	ok
else
	ko
fi
echo

run "Test option --exec and DOSHLVL environment variable"
if container="$(dosh --detach)" && \
   DOSHLVL="1" dosh --exec "$container" --working-directory "$HOME"  -c 'echo "DOSHLVL=$DOSHLVL"' | tee /dev/stderr | \
   diff - <(echo "DOSHLVL=2"                                                                      | tee /dev/stderr ) && \
   "${docker[@]}" rm -f "$container"
then
	ok
else
	ko
fi
echo

run "Test DOSHLVL environment variable"
if DOSHLVL="1" dosh  -c 'echo "DOSHLVL=$DOSHLVL"' | tee /dev/stderr | \
   diff - <(echo "DOSHLVL=2"                      | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test DOSH_DOCKER environment variable"
if DOSH_DOCKER="echo docker" dosh | tee /dev/stderr | \
   grep -q "docker run --rm --init --env TINI_KILL_PROCESS_GROUP=1 --volume $PWD:$PWD:rw --user $UID:${GROUPS[0]} --env USER=$USER --env HOME=$HOME --interactive --workdir $PWD --env DOSHLVL=1 --entrypoint /bin/sh dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+"
then
	ok
else
	ko
fi
echo

run "Test with a busybox based distro (/bin/ash + adduser/addgroup)"
if DOSHELL=/bin/ash dosh --dockerfile docker/tests/Dockerfile.alpine --build -c "cat /etc/os*release" | tee /dev/stderr | \
   grep -q '^ID=alpine$'
then
	ok
else
	ko
fi
echo

run "Test DOSH_DOCKER_RUN_EXTRA_OPTS environment variable"
if DOSH_DOCKER_RUN_EXTRA_OPTS="--volume $PWD:$HOME/.local/bin --env PATH=$HOME/.local/bin:/usr/bin" \
   dosh -c "which dosh" | tee /dev/stderr | grep -q "$HOME/.local/bin/dosh"
then
	ok
else
	ko
fi
echo

run "Test DOSH_DOCKER_RUN_EXTRA_OPTS environment variable with whitespace"
if DOSH_DOCKER_RUN_EXTRA_OPTS="--env FOO=bar\ baz" dosh -c env 2>&1 | tee /dev/stderr | \
   grep -q "^FOO=bar baz$"
then
	ok
else
	ko
fi
echo

run "Test DOSH_DOCKER_RUN_EXTRA_OPTS environment variable with echo short option -e"
if DOSH_DOCKER_RUN_EXTRA_OPTS="-e ECHO_SHORT_OPTION=true" dosh --dry-run 2>&1 | tee /dev/stderr | \
   grep -q "${docker[*]} run --rm --init --env TINI_KILL_PROCESS_GROUP=1 --volume $PWD:$PWD:rw --user $UID:${GROUPS[0]} --env USER=$USER --env HOME=$HOME --interactive --workdir $PWD --env DOSHLVL=1 --entrypoint /bin/sh -e ECHO_SHORT_OPTION=true dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+"
then
	ok
else
	ko
fi
echo

run "Test --no-extra-options option"
if DOSH_DOCKER_RUN_EXTRA_OPTS="--volume $PWD:$HOME/.local/bin --env PATH=$HOME/.local/bin:/usr/bin" \
   dosh --no-extra-options -c "which sh" | tee /dev/stderr | grep -q '/bin/sh'
then
	ok
else
	ko
fi
echo

run "Test DOSH_DOCKER_KILL_EXTRA_OPTS environment variable with an option and its argument"
if DOSH_DOCKER="printf [%s]" DOSH_DOCKER_KILL_EXTRA_OPTS="--signal KILL" \
   dosh --kill foo 2>&1 | tee /dev/stderr | \
   grep -q '^\[kill\]\[--signal\]\[KILL\]\[foo\]$'
then
	ok
else
	ko
fi
echo

run "Test --tag option"
if dosh --tag | tee /dev/stderr | \
   grep -q "^dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+$"
then
	ok
else
	ko
fi
echo

run "Test --tag option with username docker"
if USER=docker dosh --tag | tee /dev/stderr | \
   grep -q "^dosh-docker-[0-9a-z]\{64\}-[0-9a-z-]\+$"
then
	ok
else
	ko
fi
echo

run "Test --tag option with username dosh@portay.io to sanitize"
if USER=dosh@portay.io dosh --tag | tee /dev/stderr | \
   grep -q "^dosh-dosh_portay.io-[0-9a-z]\{64\}-[0-9a-z-]\+$"
then
	ok
else
	ko
fi
echo

run "Test --tag option with --dockerfile option"
if dosh --tag --dockerfile docker/tests/Dockerfile.fedora | tee /dev/stderr | \
   grep -q "^dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+$"
then
	ok
else
	ko
fi
echo

run "Test --tag option with --directory and --dockerfile option in a busybox based distro"
if ( cd .. && dir="${OLDPWD##*/}" && \
     dosh --tag --directory "$dir" --dockerfile docker/tests/Dockerfile.alpine | tee /dev/stderr | \
     grep -q "^dosh-$USER-[0-9a-z]\{64\}-[0-9a-z-]\+$" )
then
	ok
else
	ko
fi
echo

run "Test tags are identical when Dockerfiles are identicals"
if          dosh --tag                                       | tee /dev/stderr | \
   diff - <(dosh --tag --dockerfile "$PWD/docker/Dockerfile" | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test tags are different when Dockerfiles are differents"
if !        dosh --tag                                | tee /dev/stderr | \
   diff - <(dosh --tag --dockerfile docker/tests/Dockerfile.fedora | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test when user is set in Dockerfile"
if dosh --dockerfile docker/tests/Dockerfile.user -c "whoami" | tee /dev/stderr | \
   grep -q "^$USER$"
then
	ok
else
	ko
fi
echo

IFS=":" read -r -a did <<< "$(grep '^docker' /etc/group)"
sed -e "s,@USER@,$USER,g" \
    -e "s,@GROUP@,${GROUPS[0]},g" \
    -e "s,@UID@,$UID,g" \
    -e "s,@GID@,${GROUPS[0]},g" \
    -e "s,@HOME@,$HOME,g" \
    -e "s,@DID_GID@,${did[2]},g" \
    docker/tests/Dockerfile.me.in >docker/tests/Dockerfile.me

run "Test when user/group already exists with same UID/GID in Dockerfile"
if          dosh --rebuild --dockerfile docker/tests/Dockerfile.me -c 'echo "$(id -un):$(id -u):$(id -g)"' | tee /dev/stderr | \
   diff - <(/bin/sh                                                -c 'echo "$(id -un):$(id -u):$(id -g)"' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test USER and HOME are set to user's values"
if          dosh --rebuild --dockerfile docker/tests/Dockerfile.me -c 'echo "$USER:$HOME"' | tee /dev/stderr | \
   diff - <(sh                                                     -c 'echo "$USER:$HOME"' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test --rmi option"
if   DOSH_DOCKERFILE=docker/tests/Dockerfile.me \
     dosh --rmi
then
	ok
else
	ko
fi
echo
rm -f docker/tests/Dockerfile.me

uid="$((UID+1))"
gid="$((GROUPS[0]+1))"
sed -e "s,@USER@,$USER,g" \
    -e "s,@GROUP@,${GROUPS[0]},g" \
    -e "s,@UID@,$uid,g" \
    -e "s,@GID@,$gid,g" \
    -e "s,@HOME@,$HOME,g" \
    -e "s,@DID_GID@,${did[2]},g" \
    docker/tests/Dockerfile.me.in >docker/tests/Dockerfile.not-me
cat docker/tests/Dockerfile.not-me

run "Test when user/group already exists with different UID/GID in Dockerfile"
if          dosh --rebuild --dockerfile docker/tests/Dockerfile.not-me -c 'echo "$(id -un):$(id -u):$(id -g)"' | tee /dev/stderr | \
   diff - <(sh                                                         -c 'echo "$(id -u ):$(id -u):$(id -g)"' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test --rmi option with --dockerfile option"
if   dosh --rmi --dockerfile docker/tests/Dockerfile.not-me
then
	ok
else
	ko
fi
echo
rm -f docker/tests/Dockerfile.not-me

run "Test with shopt arguments using /bin/bash (dind)"
if          dosh --shell /bin/dosh --dind -- --shell /bin/bash -- +B -x -o errexit +h -c 'echo "$-"; echo "$BASHOPTS"; shopt -s' | tee /dev/stderr | \
   diff - <(dosh                             --shell /bin/bash    +B -x -o errexit +h -c 'echo "$-"; echo "$BASHOPTS"; shopt -s' | tee /dev/stderr )
then
	ok
else
	ko
fi
echo

run "Test without pipefail bashopt argument"
if dosh --shell /bin/bash -c 'false | true'
then
	ok
else
	ko
fi
echo

run "Test with pipefail bashopt argument"
if ! dosh --shell /bin/bash -o pipefail -c 'false | true'
then
	ok
else
	ko
fi
echo

run "Test specific bash options (short form)"
if DOSHELL=/bin/bash dosh -p -c 'echo "$-"' | tee /dev/stderr | \
   grep -q p
then
	ok
else
	ko
fi
echo

run "Test specific dash options (short form)"
if DOSHELL=/bin/dash dosh -p -c 'echo "$-"' | tee /dev/stderr | \
   grep -q p
then
	ok
else
	ko
fi
echo

run "Test specific zsh options (short form)"
if DOSHELL=/bin/zsh dosh -p -c 'echo "$-"' | tee /dev/stderr | \
   grep -q p
then
	ok
else
	ko
fi
echo

run "Test specific bash options (complete form)"
if DOSHELL=/bin/bash dosh -O compat31 -c 'shopt compat31 | grep on'
then
	ok
else
	ko
fi
echo

run "Test specific bash options (optional argument)"
if DOSHELL=/bin/bash dosh +O < <(echo whoami)
then
	ok
else
	ko
fi
echo

run "Test specific bash options (long form)"
if echo 'echo "$0" "$@"; shopt -q login_shell && echo login' | \
   DOSHELL=/bin/bash dosh --login -s one two three | tee /dev/stderr | \
   tail -n 2 | diff - <(echo "/bin/bash one two three"; echo login)
then
	ok
else
	ko
fi
echo

run "Test specific zsh options (long form)"
if echo 'echo "$0" "$@"; [[ -o login ]] && echo login' | \
   DOSHELL=/bin/zsh dosh --login -s one two three | tee /dev/stderr | \
   tail -n 2 | diff - <(echo "/bin/zsh one two three"; echo login)
then
	ok
else
	ko
fi
echo

run "Test specific bash options (long form with argument)"
if echo 'echo "$0" "$@"' | \
   DOSHELL=/bin/bash dosh --rcfile /dev/null -s one two three | tee /dev/stderr | \
   tail -n 1 | diff - <(echo "/bin/bash one two three")
then
	ok
else
	ko
fi
echo

run "Test specific zsh options (long form with argument)"
if echo 'emulate; echo "$0" "$@"' | \
   DOSHELL=/bin/zsh dosh --emulate sh -s one two three | tee /dev/stderr | \
   tail -n 2 | diff - <(echo sh; echo "/bin/zsh one two three")
then
	ok
else
	ko
fi
echo

run "Test series of short options"
if dosh -ec 'echo "$-"' | tee /dev/stderr | grep -q 'e'
then
	ok
else
	ko
fi
echo

run "Test series of short options ending with option"
if dosh -co errexit 'echo "$-"' | tee /dev/stderr | grep -q 'e'
then
	ok
else
	ko
fi
echo

run "Test --ls option"
if dosh --ls
then
	ok
else
	ko
fi
echo

if [[ $DO_RMI_TESTS ]]
then
	rmi
else
	cat <<EOF >&2
Note: --rmi tests are disabled by default!
      Set DO_RMI_TESTS=1 to enable --rmi tests.

EOF
fi
