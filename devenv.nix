{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;
  legacyPkgs = import inputs.nixpkgs-python-legacy { inherit system; };

  mkPython =
    python: version:
    pkgs.writeShellScriptBin "python${version}" ''
      exec ${python}/bin/python${version} "$@"
    '';
in
{
  packages = with pkgs; [
    postgresql_18
    postgresql.pg_config
    pkg-config
    openssl

    (mkPython legacyPkgs.python38 "3.8")
    (mkPython legacyPkgs.python39 "3.9")
    (mkPython legacyPkgs.python310 "3.10")

    (mkPython pkgs.python311 "3.11")
    (mkPython pkgs.python312 "3.12")
    (mkPython pkgs.python313 "3.13")
    (mkPython pkgs.python314 "3.14")
  ];

  languages = {
    python = {
      enable = true;
      package = pkgs.python314;
      uv.enable = true;
    };
  };

  env = {
    CPPFLAGS = "-I${pkgs.openssl.dev}/include";
    LDFLAGS = "-L${pkgs.openssl.out}/lib";
    PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
  };
}
