{
  description = "packageinfo - Extract information of dub dependencies and provide them at runtime";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in {
      packages = forAll (pkgs: {
        default = pkgs.buildDubPackage {
          pname = "packageinfo";
          version = self.shortRev or "dirty";
          src = ./.;
          dubLock = ./dub-lock.json;
          dubBuildFlags = [ "--config=application" ];
          installPhase = ''
            runHook preInstall
            install -Dm755 out/main/packageinfo -t $out/bin
            runHook postInstall
          '';
          meta = {
            description = "Extract information of dub dependencies and provide them at runtime";
            license = pkgs.lib.licenses.mit;
            mainProgram = "packageinfo";
          };
        };
      });
    };
}
