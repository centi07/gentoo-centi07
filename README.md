# gentoo-centi07

A personal Gentoo overlay.

| Package | Description |
|---|---|
| `app-portage/altpkg` | [altpkg](https://github.com/centi07/altpkg), one set of package manager commands for Gentoo, Debian/Ubuntu and Arch |
| `net-im/equibop` | [Equibop](https://github.com/Equicord/Equibop), a Discord desktop app with Equicord, built from source |
| `net-im/equibop-bin` | Equibop, prebuilt release |
| `net-p2p/qbittorrent-enhanced` | [qBittorrent Enhanced Edition](https://github.com/c0re100/qBittorrent-Enhanced-Edition), an unofficial enhanced version of the qBittorrent BitTorrent client |

## Adding the overlay

### With eselect-repository

```sh
sudo emerge --ask --noreplace app-eselect/eselect-repository dev-vcs/git
sudo eselect repository add gentoo-centi07 git https://github.com/centi07/gentoo-centi07.git
sudo emaint sync -r gentoo-centi07
```

### Manually

With `dev-vcs/git` installed, create `/etc/portage/repos.conf/gentoo-centi07.conf`:

```ini
[gentoo-centi07]
location = /var/db/repos/gentoo-centi07
sync-type = git
sync-uri = https://github.com/centi07/gentoo-centi07.git
```

Then sync it:

```sh
sudo emaint sync -r gentoo-centi07
```

## Installing packages

```sh
sudo emerge --ask app-portage/altpkg
```

`net-im/equibop` and `net-im/equibop-bin` cannot be installed together.

`net-im/equibop-bin` is marked as testing. On a stable system, accept it first:

```sh
sudo mkdir -p /etc/portage/package.accept_keywords
echo 'net-im/equibop-bin' | sudo tee /etc/portage/package.accept_keywords/equibop-bin
sudo emerge --ask net-im/equibop-bin
```

`net-im/equibop` needs `dev-lang/bun-bin` from the
[GURU](https://wiki.gentoo.org/wiki/Project:GURU) overlay. On a stable system,
accept that package's testing keyword as well:

```sh
sudo eselect repository enable guru
sudo emaint sync -r guru
sudo mkdir -p /etc/portage/package.accept_keywords
echo 'dev-lang/bun-bin' | sudo tee /etc/portage/package.accept_keywords/bun-bin
sudo emerge --ask net-im/equibop
```

## Removing the overlay

```sh
sudo eselect repository remove gentoo-centi07
```
