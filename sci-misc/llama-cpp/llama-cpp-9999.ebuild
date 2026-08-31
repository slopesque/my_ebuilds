# Based-on: guru repository

EAPI=8

ROCM_VERSION="6.3"

inherit cmake cuda rocm linux-info

CONFIG_CHECK=""
TINY_LLAMAS_COMMIT="99dd1a73db5a37100bd4ae633f4cfce6560e1567"
ROCM_MINIMUM_VERSION="${ROCM_VERSION}"

DESCRIPTION="Port of Facebook's LLaMA model in C/C++"
HOMEPAGE="https://github.com/ggml-org/llama.cpp"

if [[ ${PV} == *9999* ]]; then
    inherit git-r3
    EGIT_REPO_URI="https://github.com/ggml-org/llama.cpp.git"
else
    REMOTE_PV="b${PV#0_pre}"
    SRC_URI="https://github.com/ggml-org/llama.cpp/archive/refs/tags/${REMOTE_PV}.tar.gz"
	S="${WORKDIR}/llama.cpp-${REMOTE_PV}"
fi

SRC_URI+="
	examples? (
		https://huggingface.co/ggml-org/tiny-llamas/resolve/${TINY_LLAMAS_COMMIT}/stories15M-q4_0.gguf
			-> ggml-org_models_tinyllamas_stories15M-q4_0-${TINY_LLAMAS_COMMIT}.gguf
	)
"
KEYWORDS="~amd64"
LICENSE="MIT"
SLOT="0"

# First section gathers global options, second GGML-related options, and third
# llama.cpp options
IUSE="
	lto
	static
	werror

	blis
	cuda
	+cpu
	flexiblas
	openblas
	opencl
	+openmp
	openssl
	openvino
	vulkan
	rocm
	rpc
	wmma

	+app
	examples
	+mtmd
	+server
	tests
	+tools
	+ui
"

REQUIRED_USE="
	?? (
		openblas
		blis
		flexiblas
	)

	app? ( tools )
	server? ( tools )
	ui? ( tools server )
	wmma? ( rocm )
"

# NOTE: If one day someone uses it with the rpc flag, they will need libibverbs
#       which so far does not have an ebuild on Gentoo's official repositories,
#       nor guru's.
CDEPEND="
	blis? ( sci-libs/blis:= )
	cuda? ( dev-util/nvidia-cuda-toolkit:= )
	flexiblas? ( sci-libs/flexiblas:= )
	openblas? ( sci-libs/openblas:= )
	openmp? ( llvm-runtimes/openmp:= )
	openssl? ( dev-libs/openssl:= )
	rocm? (
		>=dev-utils/hip-${ROCM_MINIMUM_VERSION}:=
		>=sci-libs/hipBLAS-${ROCM_MINIMUM_VERSION}:=
		wmma? ( >=sci-libs/rocWMMA-${ROCM_MINIMUM_VERSION}:= )
	)
"
DEPEND="${CDEPEND}
    opencl? ( dev-util/opencl-headers )
	vulkan? (
		dev-util/spirv-headers
		dev-util/vulkan-headers
	)
	ui? ( net-libs/nodejs[npm] )
"
RDEPEND="${CDEPEND}
    dev-python/numpy
	opencl? ( dev-lins/opencl-icd-loader )
	vulkan? ( media-libs/vulkan-loader )
"
BDEPEND="
	media-libs/shaderc
"

pkg_setup() {
	if use rocm; then
		ERROR_HSA_AMG_SVM="To use ROCm/HIP, you need to have the HSA_AMD_SVM option enabled in your kernel config."
		CONFIG_CHECK+="~HSA_AMD_SVM"

		check_extra_config
	fi
}

src_prepare() {
	if use cuda; then
		cuda_src_prepare
	fi

	cmake_src_prepare

	if use examples; then
		mkdir -p "{BUILD_DIR}/tinyllamas" || die
		cp "${DISTDIR}/ggml-org_models_tinyllamas_stories15m-q4_0-${TINY_LLAMAS_COMMIT}.gguf" \
			"${BUILD_DIR}/tinyllamas/stories15M-q4_0.gguf" || die
	fi
}

src_configure() {
	local mycmakeargs=(
		-DCMAKE_SKIP_BUILD_RPATH=ON

		-DGGML_CCACHE=off
		-DGGML_CUDA=$(usex cuda)
		-DGGML_FATAL_WARNINGS=$(usex werror)
		-DGGML_LTO=$(usex lto)
		-DGGML_OPENCL=$(usex opencl)
		-DGGML_OPENMP=$(usex openmp)
		-DGGML_RPC=$(usex rpc)
		-DGGML_STATIC=$(usex static)
		-DGGML_VULKAN=$(usex vulkan)

		-DLLAMA_STANDALONE=off
		-DLLAMA_BUILD_APP=$(usex app)
		-DLLAMA_BUILD_EXAMPLES=$(usex examples)
		-DLLAMA_BUILD_MTMD=$(usex mtmd)
		-DLLAMA_BUILD_UI=$(usex ui)
		-DLLAMA_BUILD_SERVER=$(usex server)
		-DLLAMA_BUILD_TESTS=$(usex tests)
		-DLLAMA_BUILD_TOOLS=$(usex tools)
		-DLLAMA_FATAL_WARNINGS=$(usex werror)
		-DLLAMA_OPENSSL=$(usex openssl)
	)

	if use tools || use examples ; then
		-DLLAMA_BUILD_COMMON=on
	fi

	if use openblas ; then
		mycmakeargs+=(
			-DGGML_BLAS=ON -DGGML_BLAS_VENDOR=OpenBLAS
		)
	elif use blis ; then
		mycmakeargs+=(
			-DGGML_BLAS=ON -DGGML_BLAS_VENDOR=FLAME
		)
	elif use flexiblas ; then
		mycmakeargs+=(
			-DGGML_BLAS=ON -DGGML_BLAS_VENDOR=FlexiBLAS
		)
	fi

	if use cuda; then
		mycmakeargs+=(
			-DCMAKE_CUDA_HOST_COMPILER="$(cuda_gccdir)/g++"
			-DCMAKE_CUDA_FLAGS="${NVCCFLAGS}"
		)
	fi

	if use rocm; then
		rocm_use_hipcc
		mycmakeargs+=(
			-DGGML_HIP=ON
			-DAMDGPU_TARGETS=$(get_amdgpu_flags)
			-DGGML_HIP_ROCWMMA_FATTN=$(usex wmma)
		)
	fi

	cmake_src_configure
}

src_install() {
	cmake_src_install

	if use rpc; then
		dobin "${BUILD_DIR}/bin/ggml-rpc-server"
	fi
}
