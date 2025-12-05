# Copyright 1999-2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake cuda

DESCRIPTION="A header-only C++ Computing Library for OpenCL"
HOMEPAGE="https://github.com/boostorg/compute"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/boostorg/compute"
else
	SRC_URI="https://github.com/boostorg/compute/archive/boost-${PV}.tar.gz -> ${P}.tar.gz"
	S="${WORKDIR}"/compute-boost-${PV}
	KEYWORDS="~amd64"
fi

LICENSE="Boost-1.0"
SLOT="0"
IUSE="benchmark bolt cache cpp11 cuda eigen examples opencv qt tbb test threads vtk"
RESTRICT="!test? ( test )"

RDEPEND="
	dev-libs/boost
	virtual/opencl
	>=dev-libs/boost-1.54
"
DEPEND="${RDEPEND}"

PATCHES=( "${FILESDIR}"/${P}-libdir.patch )

src_prepare() {
	cmake_src_prepare
	use cuda && cuda_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DCMAKE_POLICY_VERSION_MINIMUM=3.10
		-DCMAKE_POLICY_DEFAULT_CMP0167="OLD"

		-DBOOST_COMPUTE_USE_OFFLINE_CACHE=$(usex cache)
		-DBOOST_COMPUTE_USE_CPP11=$(usex cpp11)
		-DBOOST_COMPUTE_THREAD_SAFE=$(usex threads)
		-DBOOST_COMPUTE_HAVE_EIGEN=$(usex eigen)
		-DBOOST_COMPUTE_HAVE_OPENCV=$(usex opencv)
		-DBOOST_COMPUTE_HAVE_QT=$(usex qt)
		-DBOOST_COMPUTE_HAVE_VTK=$(usex vtk)
		-DBOOST_COMPUTE_HAVE_CUDA=$(usex cuda)
		-DBOOST_COMPUTE_HAVE_TBB=$(usex tbb)
		-DBOOST_COMPUTE_HAVE_BOLT=$(usex bolt)
		-DBOOST_COMPUTE_BUILD_TESTS=$(usex test)
		-DBOOST_COMPUTE_BUILD_BENCHMARKS=$(usex benchmark)
		-DBOOST_COMPUTE_BUILD_EXAMPLES=$(usex examples)
	)

	if use cuda; then
		local -x CUDAHOSTCXX="$(cuda_gccdir)"
		cuda_add_sandbox
		addpredict "/dev/char"
	fi

	cmake_src_configure
}

src_test() {
	if use cuda; then
		cuda_add_sandbox -w
	fi

	addwrite /dev/dri

	local CMAKE_SKIP_TESTS=(
		"^core.command_queue$"
		"^core.context$"
		"^core.device$"
		"^core.kernel$"
		"^core.pipe$"
		"^core.program$"
	)

	cmake_src_test -j1
}
