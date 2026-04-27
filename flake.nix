{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      devShells = forAllSystems (system: {
        default =
          let
            pkgs = nixpkgs.legacyPackages.${system};
            litellm-pkg = pkgs.python313Packages.litellm;
          in
          pkgs.mkShell {
            packages =
              with pkgs;
              [
                sops
                age
                litellm-pkg
                uv
              ]
              ++ litellm-pkg.optional-dependencies.proxy
              ++ litellm-pkg.optional-dependencies.extra_proxy;

            shellHook = ''
              # Install langfuse 2.x into local .python-libs (langfuse 4.x broke litellm compat)
              if ! python3 -c "import langfuse; from importlib.metadata import version; v=version('langfuse'); assert v.startswith('2.')" 2>/dev/null; then
                echo "Installing langfuse 2.x via uv..."
                uv pip install --target .python-libs --python "$(which python3)" 'langfuse>=2.0.0,<3.0.0' --quiet
                # Remove deps that conflict with nix-provided packages
                cd .python-libs && rm -rf pydantic pydantic-*.dist-info pydantic_core pydantic_core-*.dist-info annotated_types annotated_types-*.dist-info anyio anyio-*.dist-info backoff backoff-*.dist-info certifi certifi-*.dist-info charset_normalizer charset_normalizer-*.dist-info h11 h11-*.dist-info httpcore httpcore-*.dist-info httpx httpx-*.dist-info idna idna-*.dist-info packaging packaging-*.dist-info requests requests-*.dist-info typing_extensions typing_extensions-*.dist-info typing_extensions.py typing_inspection typing_inspection-*.dist-info urllib3 urllib3-*.dist-info wrapt wrapt-*.dist-info __pycache__ *.so && cd ..
              fi
              export PYTHONPATH="$(pwd)/.python-libs:$PYTHONPATH"
            '';
          };
      });
    };
}
