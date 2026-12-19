{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nuget-packageslock2nix = {
      url = "github:mdarocha/nuget-packageslock2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nuget-packageslock2nix, ... }: {
    packages.x86_64-linux.default =
      let
        pkgs = import nixpkgs { system = "x86_64-linux"; };
      in
      pkgs.buildDotnetModule {
        pname = "example";
        version = "0.0.1";
        src = ./.;
        # Match the SDK to the project's TargetFramework. The nixpkgs default SDK
        # can move to a newer major version, which then can't restore the
        # runtime and targeting packs of an older target framework offline.
        dotnet-sdk = pkgs.dotnetCorePackages.sdk_10_0;
        dotnet-runtime = pkgs.dotnetCorePackages.runtime_10_0;
        nugetDeps = nuget-packageslock2nix.lib {
          system = "x86_64-linux";
          name = "example";
          lockfiles = [
            ./packages.lock.json
          ];
        };
      };

    devShells.x86_64-linux.default =
      let
        pkgs = import nixpkgs { system = "x86_64-linux"; };
      in
      pkgs.mkShell {
        buildInputs = [
          pkgs.dotnetCorePackages.sdk_10_0
        ];
      };
  };
}
