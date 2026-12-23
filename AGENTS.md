# rust-builds

- All new release derivations must produce statically linked, standalone executables. Use `pkgsStatic`; don't ship binaries that rely on the build runner's linker or shared libraries.
- Set `passthru.binaryRelease` to the release tag suffix. CI checks the executable and generates `binary-hash.nix`; don't edit the hash by hand or overwrite a published binary release. Change the suffix when changing the build without an upstream version bump.
- `.#<name>-source` builds from source; `.#<name>` downloads the release for standalone packages. Existing dynamic packages stay on the legacy path until migrated.
