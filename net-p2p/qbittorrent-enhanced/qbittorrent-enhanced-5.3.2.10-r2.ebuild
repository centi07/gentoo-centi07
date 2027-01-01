# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake edo systemd xdg

DESCRIPTION="Unofficial enhanced version of qBittorrent, a BitTorrent client in C++ and Qt"
HOMEPAGE="https://github.com/c0re100/qBittorrent-Enhanced-Edition"
SRC_URI="https://github.com/c0re100/qBittorrent-Enhanced-Edition/archive/release-${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/qBittorrent-Enhanced-Edition-release-${PV}"

# MIT: bundled Lua and LuaBridge
LICENSE="GPL-2+-with-openssl-exception GPL-3+-with-openssl-exception MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"
IUSE="+dbus +gui test webui"
RESTRICT="!test? ( test )"
REQUIRED_USE="
	|| ( gui webui )
	dbus? ( gui )
"

# Minimum versions: see the top of CMakeLists.txt
RDEPEND="
	!net-p2p/qbittorrent
	>=dev-libs/boost-1.76:=
	>=dev-libs/openssl-3.0.2:=
	>=dev-qt/qtbase-6.6:6[network,ssl,sql,sqlite,xml]
	>=net-libs/libtorrent-rasterbar-2.0.10:=
	>=virtual/zlib-1.2.11:=
	gui? (
		>=dev-qt/qtbase-6.6:6[dbus?,gui,widgets]
		>=dev-qt/qtsvg-6.6:6
	)
"
DEPEND="${RDEPEND}"
BDEPEND="
	>=dev-qt/qttools-6.6:6[linguist]
	virtual/pkgconfig
"

DOCS=( AUTHORS Changelog {CONTRIBUTING,README}.md )

src_configure() {
	local mycmakeargs=(
		-DVERBOSE_CONFIGURE=ON
		-DSTACKTRACE=$(usex !elibc_musl) # musl lacks execinfo.h
		-DTESTING=$(usex test)
		-DGUI=$(usex gui)
		-DDBUS=$(usex dbus)
		-DWEBUI=$(usex webui)
		# The service runs qbittorrent-nox, which is only built without the GUI.
		-DSYSTEMD=$(usex !gui)
		-DSYSTEMD_SERVICES_INSTALL_DIR="$(systemd_get_systemunitdir)"
	)
	cmake_src_configure
}

src_test() {
	# Number formatting tests expect a decimal point.
	local -x LC_ALL=C.UTF-8

	# Tests are enabled in a subdirectory, so ctest does not find them from the top.
	cd "${BUILD_DIR}"/test || die
	edo ctest --output-on-failure .
}
