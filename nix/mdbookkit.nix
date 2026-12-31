{
  rustPlatform,
  fetchFromGitHub,
  libgit2,
  pkg-config,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mdbookkit";
  version = "3.0.3";

  src = fetchFromGitHub {
    owner = "tonywu6";
    repo = "mdbookkit";
    # This applies to mdbook-permalinks as well
    tag = "mdbook-rustdoc-links-v${finalAttrs.version}";
    hash = "sha256-RxDk5vSYZd9hJICall9gz2d7o2KpC1k8CF6K8+RNkW4=";
  };

  cargoHash = "sha256-PoDL8UN75mNZP1Up8BdsLAkMsSkWH/+Ln0OIQ/cDNAQ=";

  # nixpkgs builds Rust packages with LIBGIT2_NO_VENDOR set.
  nativeBuildInputs = [pkg-config];
  buildInputs = [libgit2];

  # Tests either require git or internet access
  doCheck = false;
})
