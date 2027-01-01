# Copyright 2024-2027 centi07
# Distributed under the terms of the MIT License

EAPI=8

inherit optfeature toolchain-funcs

DESCRIPTION="Universal package manager wrapper for Gentoo, Debian/Ubuntu and Arch"
HOMEPAGE="https://github.com/centi07/altpkg"
SRC_URI="https://github.com/centi07/altpkg/releases/download/v${PV}/${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="sys-apps/portage"

src_compile() {
	emake CC="$(tc-getCC)"
}

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" SYSCONFDIR="${EPREFIX}/etc" install
	einstalldocs
}

pkg_postinst() {
	optfeature "fast search, info and list" app-portage/eix
	optfeature "files, owner, depends and clean" app-portage/gentoolkit
	optfeature "cleaning old kernels (clean -k)" app-admin/eclean-kernel
	optfeature "overlay management" app-eselect/eselect-repository
}
