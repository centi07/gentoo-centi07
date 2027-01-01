# Copyright 2027 centi07
# Distributed under the terms of the MIT License

EAPI=8

inherit cmake xdg

DESCRIPTION="Graphical package browser and installer based on altpkg"
HOMEPAGE="https://github.com/centi07/altpkg-gui"
SRC_URI="https://github.com/centi07/altpkg-gui/releases/download/v${PV}/${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DEPEND="
	>=dev-qt/qtbase-6.6:6[dbus,gui,network,widgets]
	>=x11-libs/qtermwidget-2:=
"
RDEPEND="
	${DEPEND}
	>=app-portage/altpkg-1.10.10
	app-portage/eix
	sys-auth/polkit
"
BDEPEND="dev-qt/qttools:6[linguist]"
