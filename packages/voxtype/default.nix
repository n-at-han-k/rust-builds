{ lib
, rustPlatform
, fetchFromGitHub
, cmake
, pkg-config
, clang
, llvmPackages
, git
, alsa-lib
, openssl
, stdenv
}:

# Upstream's default build (CPU Whisper, no features), unwrapped. No
# completions/default-config installs: the workflow publishes every file
# under $out as a release asset, and a completion file would collide with
# the `voxtype` binary asset.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "voxtype";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "peteonrails";
    repo = "voxtype";
    rev = "v${finalAttrs.version}";
    hash = "sha256-OT0tVSi9x3U7NwgZU00mojXk3RRWxuFoezpdSknLmmU=";
  };

  cargoLock.lockFile = finalAttrs.src + "/Cargo.lock";

  nativeBuildInputs = [ cmake pkg-config clang llvmPackages.libclang git ];
  buildInputs = [ alsa-lib openssl ];

  # Required for whisper-rs bindgen.
  LIBCLANG_PATH = "${llvmPackages.libclang.lib}/lib";

  RUSTFLAGS = lib.optionalString stdenv.hostPlatform.isx86_64 "-C target-cpu=x86-64-v3";

  preBuild = ''
    export CMAKE_BUILD_PARALLEL_LEVEL=$NIX_BUILD_CORES
  '';

  meta = {
    description = "Push-to-talk voice-to-text for Linux";
    homepage = "https://voxtype.io";
    license = lib.licenses.mit;
    mainProgram = "voxtype";
    platforms = lib.platforms.linux;
  };
})
