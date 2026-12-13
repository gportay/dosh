---
title: "Download"
permalink: /download/
excerpt: "Download dosh for Debian, Ubuntu, Raspberry Pi OS, Fedora, Asahi Linux, Arch Linux, Manjaro, macOS, and Windows."
---

<p id="dosh-os" class="notice--info" hidden></p>

## Windows Subsystem for Linux {#wsl}

Install [Docker Desktop for Windows] first, and then Ubuntu with
`wsl --install`. Turn on **Settings** › **Resources** › **WSL integration** in
Docker Desktop. Finally, in **Ubuntu**:

```console
$ curl -LO https://github.com/gportay/dosh/releases/download/9/dosh_9_all.deb
$ sudo apt install ./dosh_9_all.deb
```

## GNU/Linux {#linux}

Install [Docker Engine], and download the package of your distribution:

<div class="dosh-grid dosh-packages">
  <article class="dosh-card">
    <i class="dosh-card__icon fab fa-debian" aria-hidden="true"></i>
    <h3>Debian, Ubuntu, Raspberry Pi OS</h3>
    <p>Debian package<br><code>dosh_9_all.deb</code></p>
    <div class="dosh-card__actions">
      <a class="btn btn--primary btn--small" href="https://github.com/gportay/dosh/releases/download/9/dosh_9_all.deb">Download</a>
      <a class="dosh-sig" href="https://github.com/gportay/dosh/releases/download/9/dosh_9_all.deb.sig">Signature</a>
    </div>
  </article>
  <article class="dosh-card">
    <i class="dosh-card__icon fab fa-fedora" aria-hidden="true"></i>
    <h3>Fedora, Asahi Linux</h3>
    <p>RPM package<br><code>dosh-9-1.noarch.rpm</code></p>
    <div class="dosh-card__actions">
      <a class="btn btn--primary btn--small" href="https://github.com/gportay/dosh/releases/download/9/dosh-9-1.noarch.rpm">Download</a>
      <a class="dosh-sig" href="https://github.com/gportay/dosh/releases/download/9/dosh-9-1.noarch.rpm.sig">Signature</a>
    </div>
  </article>
  <article class="dosh-card">
    <i class="dosh-card__icon fab fa-linux" aria-hidden="true"></i>
    <h3>Arch Linux, Manjaro</h3>
    <p>Arch Linux package<br><code>dosh-9-1-any.pkg.tar.zst</code></p>
    <div class="dosh-card__actions">
      <a class="btn btn--primary btn--small" href="https://github.com/gportay/dosh/releases/download/9/dosh-9-1-any.pkg.tar.zst">Download</a>
      <a class="dosh-sig" href="https://github.com/gportay/dosh/releases/download/9/dosh-9-1-any.pkg.tar.zst.sig">Signature</a>
    </div>
  </article>
  <article class="dosh-card">
    <i class="dosh-card__icon fab fa-linux" aria-hidden="true"></i>
    <h3>Other distributions</h3>
    <p>Source archive<br><code>dosh-9.tar.gz</code></p>
    <div class="dosh-card__actions">
      <a class="btn btn--primary btn--small" href="https://github.com/gportay/dosh/archive/refs/tags/9.tar.gz">Download</a>
    </div>
  </article>
</div>

Then, install it from a terminal:

```console
$ sudo apt install ~/Downloads/dosh_9_all.deb
$ sudo dnf install ~/Downloads/dosh-9-1.noarch.rpm
$ sudo pacman -U ~/Downloads/dosh-9-1-any.pkg.tar.zst
```

Or, for other distributions, extract the archive, and install it:

```console
$ tar xf ~/Downloads/dosh-9.tar.gz
$ cd dosh-9
$ sudo make install
```

## macOS

Install [Docker Desktop for Mac], and download the package:

<div class="dosh-grid dosh-packages">
  <article class="dosh-card">
    <i class="dosh-card__icon fab fa-apple" aria-hidden="true"></i>
    <h3>macOS 26</h3>
    <p>macOS package<br><code>dosh-9.pkg</code></p>
    <div class="dosh-card__actions">
      <a class="btn btn--primary btn--small" href="https://github.com/gportay/dosh/releases/download/9/dosh-9.pkg">Download</a>
      <a class="dosh-sig" href="https://github.com/gportay/dosh/releases/download/9/dosh-9.pkg.sig">Signature</a>
    </div>
  </article>
</div>

Then, install it from a terminal:

```console
$ sudo installer -pkg ~/Downloads/dosh-9.pkg -target /
```

_Note_: The macOS package requires bash 4.2 or later, whereas macOS comes
with bash 3.2; install it using one of the third-party package managers
[Homebrew] or [MacPorts]:

```console
$ brew install bash
$ sudo port install bash
```

_Note_: The macOS package is not signed nor notarized by Apple; Gatekeeper
blocks it if opened in Finder. Install it from a terminal, as above, or allow
it in **System Settings** › **Privacy & Security** › **Open Anyway**.

## Homebrew

Install [Docker Engine] on GNU/Linux, or [Docker Desktop for Mac] on macOS, and
the third-party package manager [Homebrew]. Then, download the bottle of your
platform:

<div class="dosh-grid dosh-packages">
  <article class="dosh-card">
    <i class="dosh-card__icon fab fa-linux" aria-hidden="true"></i>
    <h3>GNU/Linux on x86_64</h3>
    <p>Homebrew bottle<br><code>dosh-9.x86_64_linux.bottle.tar.gz</code></p>
    <div class="dosh-card__actions">
      <a class="btn btn--primary btn--small" href="https://github.com/gportay/dosh/releases/download/9/dosh-9.x86_64_linux.bottle.tar.gz">Download</a>
      <a class="dosh-sig" href="https://github.com/gportay/dosh/releases/download/9/dosh-9.x86_64_linux.bottle.tar.gz.sig">Signature</a>
    </div>
  </article>
  <article class="dosh-card">
    <i class="dosh-card__icon fab fa-apple" aria-hidden="true"></i>
    <h3>macOS on Apple Silicon</h3>
    <p>Homebrew bottle for macOS 26 or later<br><code>dosh-9.arm64_tahoe.bottle.tar.gz</code></p>
    <div class="dosh-card__actions">
      <a class="btn btn--primary btn--small" href="https://github.com/gportay/dosh/releases/download/9/dosh-9.arm64_tahoe.bottle.tar.gz">Download</a>
      <a class="dosh-sig" href="https://github.com/gportay/dosh/releases/download/9/dosh-9.arm64_tahoe.bottle.tar.gz.sig">Signature</a>
    </div>
  </article>
</div>

Then, install it from a terminal:

```console
$ brew install ~/Downloads/dosh-9.x86_64_linux.bottle.tar.gz
$ brew install ~/Downloads/dosh-9.arm64_tahoe.bottle.tar.gz
```

Or, add the repository as a tap, and install it:

```console
$ brew tap gportay/dosh https://github.com/gportay/dosh
$ brew install gportay/dosh/dosh
```

[Docker Engine]: https://docs.docker.com/engine/install/
[Docker Desktop for Windows]: https://docs.docker.com/desktop/setup/install/windows-install/
[Docker Desktop for Mac]: https://docs.docker.com/desktop/setup/install/mac-install/
[Homebrew]: https://brew.sh/
[MacPorts]: https://www.macports.org/

<script>
  // Propose the section of the visitor's operating system.
  (function () {
    var ua = navigator.userAgent || "";
    var platform = ua + " " + ((navigator.userAgentData &&
                                navigator.userAgentData.platform) ||
                               navigator.platform || "");
    var os;
    if (/android|iphone|ipad|ipod/i.test(ua))
      return;
    if (/mac/i.test(platform))
      os = { id: "macos", name: "macOS" };
    else if (/win/i.test(platform))
      os = { id: "wsl", name: "Windows" };
    else if (/linux|x11|cros/i.test(platform))
      os = { id: "linux", name: "Linux" };
    if (!os || !document.getElementById(os.id))
      return;
    var notice = document.getElementById("dosh-os");
    notice.innerHTML = 'It looks like you are using ' + os.name +
      '. <a href="#' + os.id + '">Install dosh on ' + os.name + '</a>.';

    // Some browsers tell the Linux distribution in their user agent.
    var distros = [
      { re: /raspbian|raspberry/i, name: "Raspberry Pi OS", pkg: ".deb" },
      { re: /ubuntu/i, name: "Ubuntu", pkg: ".deb" },
      { re: /debian/i, name: "Debian", pkg: ".deb" },
      { re: /fedora/i, name: "Fedora", pkg: ".rpm" }
    ];
    for (var i = 0; os.id === "linux" && i < distros.length; i++) {
      if (!distros[i].re.test(ua))
        continue;
      var link = document.querySelector('.dosh-packages a[href$="' + distros[i].pkg + '"]');
      if (!link)
        break;
      notice.innerHTML = 'It looks like you are using ' + distros[i].name +
        '. <a href="' + link.href + '">Download ' + link.href.split("/").pop() +
        '</a>, and <a href="#linux">install it</a>.';
      break;
    }
    notice.hidden = false;
  })();
</script>
