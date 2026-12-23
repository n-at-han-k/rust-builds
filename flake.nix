{
  description = "Prebuilt Rust packages nothing else ships";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = [ "x86_64-linux" ];

      # A package is a directory under ./packages. That is the whole of
      # "adding a project": drop one in, the workflow picks it up.
      names = lib.attrNames (lib.filterAttrs (_: t: t == "directory") (builtins.readDir ./packages));
    in
    {
      packages = lib.genAttrs systems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          sources = lib.genAttrs names (name: pkgs.callPackage (./packages + "/${name}") { });
          releasePackage = name: source:
            let
              manifest = ./packages + "/${name}/binary-hash.nix";
              binary = import manifest;
              tag = "${name}-v${source.version}${source.binaryRelease}";
              asset = pkgs.fetchurl {
                url = "https://github.com/n-at-han-k/rust-builds/releases/download/${tag}/${binary.executable}";
                inherit (binary) hash;
              };
            in
            if !(source ? binaryRelease) then source
            else if !builtins.pathExists manifest || binary.tag != tag then
              throw "No binary published for ${tag}. Use .#${name}-source to build it."
            else pkgs.runCommand "${name}-${source.version}" { inherit (source) version meta; } ''
              install -Dm755 ${asset} "$out/bin/${binary.executable}"
            '';
        in lib.mapAttrs releasePackage sources
          // lib.mapAttrs' (name: lib.nameValuePair "${name}-source") sources
      );
    };
}
