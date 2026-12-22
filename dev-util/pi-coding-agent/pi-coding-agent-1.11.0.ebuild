# Based-on: https://gpo.zugaina.org/dev-util/pi-coding-agent

# Copyright 2026 Benny Powers
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_NPM_SCOPE="@earendil-works"

DESCRIPTION="AI coding agent CLI with interactive TUI, tool calling, and session management"
HOMEPAGE="https://pi.dev https://github.com/earendil-works/pi"
SRC_URI="
	https://registry.npmjs.org/${MY_NPM_SCOPE}/${PN}/-/${P}.tgz -> ${P}.tgz
	https://github.com/bennypowers/gentoo-overlay/releases/download/pi-coding-agent/${P}-deps.tar.xz
"
S="${WORKDIR}"

# NOTE: to generate the dependency tarball:
#       npm --cache ./npm-cache install $(portageq envvar DISTDIR)/${P}.tgz
#       tar -caf ${P}-deps.tar.xz npm-cache

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

IUSE="X wayland"

RDEPEND="
	>=net-libs/nodejs-22
	sys-apps/fd
	X? ( x11-libs/libxcb x11-misc/xclip )
	wayland? ( gui-apps/wl-clipboard )
"
BDEPEND=">=net-libs/nodejs-22[npm]"

src_unpack() {
	cd "${T}" || die "Could not cd to temporary directory"
	unpack ${P}-deps.tar.xz
}

src_install() {
	npm \
		--offline \
		--verbose \
		--progress false \
		--foreground-scripts \
		--global \
		--prefix "${ED}"/usr \
		--cache "${T}"/npm-cache \
		install "${DISTDIR}"/${P}.tgz || die "npm install failed"

	cd "${ED}"/usr/$(get_libdir)/node_modules/${MY_NPM_SCOPE}/${PN} || die "cd failed"
	einstalldocs

	# Strip non-runtime files from bundled deps (keep licenses)
	# NOTE: this part is vibe-coded :v
	local pkgdir="${ED}/usr/$(get_libdir)/node_modules/${MY_NPM_SCOPE}/${PN}"

	find "${pkgdir}"/node_modules -type f \( \
		-iname '*.md' -o -name '*.map' \
		-o -name '*.d.ts' -o -name '*.d.mts' -o -name '*.d.cts' \
		\) -delete || die
	find "${pkgdir}"/dist -type f -name '*.map' -delete || die
}
