---
title: "Download"
permalink: /download/
excerpt: "Download dosh for Debian, Ubuntu, Raspberry Pi OS, Fedora, Asahi Linux, Arch Linux, Manjaro, macOS, and Windows."
---

## Windows Subsystem for Linux {#wsl}
{: data-tab="WSL" data-icon="fab fa-windows"}

Install [WSL] with the Ubuntu distribution, and enter it, from **PowerShell**:

```console
> wsl.exe --install
> wsl.exe --distribution Ubuntu
```

Then, in **Ubuntu**, install [Docker Engine on Ubuntu]; finally, download and
install the package:

```console
$ curl -LO https://github.com/gportay/dosh/releases/download/9/dosh_9_all.deb
$ sudo apt install ./dosh_9_all.deb
```

**Note:** Ubuntu is an example: set up another distribution of WSL instead, and
install the package of that distribution, as in [GNU/Linux](#linux).
{: .notice--info}

## GNU/Linux {#linux}
{: data-tab="Linux" data-icon="fab fa-linux"}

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
    <i class="dosh-card__icon fab fa-arch-linux" aria-hidden="true"></i>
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
{: data-icon="fab fa-apple"}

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

<div class="notice--info" markdown="1">
**Note:** The macOS package requires bash 4.2 or later, whereas macOS comes
with bash 3.2; install it using one of the third-party package managers
[Homebrew] or [MacPorts]:

```console
$ brew install bash
$ sudo port install bash
```
</div>

**Note:** The macOS package is not signed nor notarized by Apple; Gatekeeper
blocks it if opened in Finder. Install it from a terminal, as above, or allow
it in **System Settings** › **Privacy & Security** › **Open Anyway**.
{: .notice--info}

## Homebrew
{: data-icon="dosh-icon dosh-icon--homebrew"}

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
[Docker Engine on Ubuntu]: https://docs.docker.com/engine/install/ubuntu/
[Docker Desktop for Mac]: https://docs.docker.com/desktop/setup/install/mac-install/
[Homebrew]: https://brew.sh/
[MacPorts]: https://www.macports.org/
[WSL]: https://learn.microsoft.com/en-us/windows/wsl/setup/environment

<script>
  // List the sections in tabs, and open the tab of the visitor's operating
  // system, unless the address names a section.
  (function () {
    var content = document.querySelector(".page__content");
    if (!content)
      return;
    var headings = Array.prototype.filter.call(content.children, function (e) {
      return e.tagName === "H2";
    });
    if (!headings.length)
      return;

    var tabs = document.createElement("div");
    var list = document.createElement("div");
    tabs.className = "dosh-tabs";
    list.className = "dosh-tabs__list";
    list.setAttribute("role", "tablist");
    tabs.appendChild(list);
    content.insertBefore(tabs, headings[0]);

    var ids = [];
    headings.forEach(function (h) {
      var tab = document.createElement("button");
      var panel = document.createElement("div");
      tab.type = "button";
      tab.className = "dosh-tabs__tab";
      tab.id = h.id + "-tab";
      tab.textContent = h.textContent;
      // Name the tab shortly on narrow screens, if the section says so.
      if (h.dataset.tab) {
        var long = document.createElement("span");
        var short = document.createElement("span");
        long.className = "dosh-tabs__long";
        long.textContent = h.textContent;
        short.className = "dosh-tabs__short";
        short.textContent = h.dataset.tab;
        short.setAttribute("aria-hidden", "true");
        tab.textContent = "";
        tab.appendChild(long);
        tab.appendChild(short);
      }
      // Show the logo of the system before its name, if the section says so.
      if (h.dataset.icon) {
        var icon = document.createElement("i");
        icon.className = "dosh-tabs__icon " + h.dataset.icon;
        icon.setAttribute("aria-hidden", "true");
        tab.insertBefore(icon, tab.firstChild);
      }
      tab.setAttribute("role", "tab");
      tab.setAttribute("aria-controls", h.id + "-panel");
      panel.className = "dosh-tabs__panel";
      panel.id = h.id + "-panel";
      panel.setAttribute("role", "tabpanel");
      panel.setAttribute("aria-labelledby", tab.id);
      // Move the section, up to the next one, to its panel.
      var next = h.nextElementSibling;
      panel.appendChild(h);
      while (next && next.tagName !== "H2" && next.tagName !== "SCRIPT") {
        var e = next;
        next = next.nextElementSibling;
        panel.appendChild(e);
      }
      list.appendChild(tab);
      tabs.appendChild(panel);
      ids.push(h.id);
      tab.addEventListener("click", function () {
        select(h.id);
        history.replaceState(null, "", "#" + h.id);
      });
    });

    function select(id) {
      ids.forEach(function (i) {
        var tab = document.getElementById(i + "-tab");
        tab.setAttribute("aria-selected", i === id ? "true" : "false");
        tab.tabIndex = i === id ? 0 : -1;
        document.getElementById(i + "-panel").hidden = i !== id;
      });
    }

    list.addEventListener("keydown", function (event) {
      var step = { ArrowLeft: -1, ArrowRight: 1 }[event.key];
      if (!step)
        return;
      var i = ids.indexOf(document.activeElement.id.replace(/-tab$/, ""));
      var id = ids[(i + step + ids.length) % ids.length];
      select(id);
      document.getElementById(id + "-tab").focus();
    });

    window.addEventListener("hashchange", function () {
      var id = location.hash.slice(1);
      if (ids.indexOf(id) !== -1) {
        select(id);
        tabs.scrollIntoView();
      }
    });

    // Open the section of the links to a tab, as the theme scrolls to them
    // without a hashchange event.
    document.addEventListener("click", function (event) {
      var link = event.target.closest && event.target.closest('a[href^="#"]');
      var id = link && link.getAttribute("href").slice(1);
      if (ids.indexOf(id) !== -1) {
        select(id);
        tabs.scrollIntoView();
      }
    });

    // Open the section of the visitor's operating system.
    var ua = navigator.userAgent || "";
    var platform = ua + " " + ((navigator.userAgentData &&
                                navigator.userAgentData.platform) ||
                               navigator.platform || "");
    var os;
    if (/android|iphone|ipad|ipod/i.test(ua))
      os = undefined;
    else if (/mac/i.test(platform))
      os = "macos";
    else if (/win/i.test(platform))
      os = "wsl";
    else if (/linux|x11|cros/i.test(platform))
      os = "linux";
    if (ids.indexOf(os) === -1)
      os = undefined;

    var hash = location.hash.slice(1);
    select(ids.indexOf(hash) !== -1 ? hash : os || ids[0]);

    // Highlight the cards of the packages of the visitor's system, found by
    // the extension of their downloads. Some browsers tell the Linux
    // distribution in their user agent.
    function highlight(extension) {
      var link = document.querySelector('.dosh-card a[href$="' + extension + '"]');
      if (link)
        link.closest(".dosh-card").classList.add("dosh-card--system");
    }
    var distros = [
      { re: /debian|ubuntu|raspbian|raspberry/i, extension: ".deb" },
      { re: /fedora/i, extension: ".rpm" },
      { re: /\barch\b|archlinux|manjaro/i, extension: ".pkg.tar.zst" }
    ];
    if (os === "macos") {
      highlight(".pkg");
      highlight(".arm64_tahoe.bottle.tar.gz");
    } else if (os === "linux") {
      distros.forEach(function (distro) {
        if (distro.re.test(ua))
          highlight(distro.extension);
      });
      if (/x86_64|amd64/i.test(platform))
        highlight(".x86_64_linux.bottle.tar.gz");
    }
  })();
</script>
