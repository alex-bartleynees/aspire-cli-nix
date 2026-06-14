{ lib
, stdenvNoCC
, fetchurl
, autoPatchelfHook  
, makeWrapper
, openssl
, libgcc
, zlib
, icu
}:

let
  version = "13.3.5";
  urlVersion = "13.3.5-preview.1.26270.6";

  ridMap = {
    "x86_64-linux"   = "linux-x64";
    "aarch64-linux"  = "linux-arm64";
    "x86_64-darwin"  = "osx-x64";
    "aarch64-darwin" = "osx-arm64";
  };

  hashes = {
    "x86_64-linux"   = "sha256-alY5bWjhg69b+XfUfPcFjZXqKYeI0W00PwQlilaYKXI=";
    "aarch64-linux"  = "sha256-KopyWb5hP6DoglMDRmOknxEd0QRHPDfQtokAz6KcYI4=";
    "x86_64-darwin"  = "sha256-2vzxYzpvKXDAF9dSh/UCsKAz1l/2rKwCiZ8nYfjRbGI=";
    "aarch64-darwin" = "sha256-eugYG+xt7hLRz7A53SAdfPtxtRxnSw8GqFP0AnQq+9M=";
  };

  rid = ridMap.${stdenvNoCC.hostPlatform.system}
    or (throw "aspire-cli: unsupported system ${stdenvNoCC.hostPlatform.system}");

  hash = hashes.${stdenvNoCC.hostPlatform.system};

  src = fetchurl {
    url = "https://ci.dot.net/public/aspire/${urlVersion}/aspire-cli-${rid}-${version}.tar.gz";
    inherit hash;
  };

in stdenvNoCC.mkDerivation {
  pname = "aspire-cli";
  inherit version src;

  # autoPatchelfHook rewrites ELF interpreter paths for NixOS — essential
  # since this is a pre-built binary not built for NixOS's /lib64/ld-linux.so
  nativeBuildInputs = [ autoPatchelfHook makeWrapper ];

  # Libraries the binary dynamically links against
  buildInputs = [ openssl libgcc zlib icu ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    tar -xzf $src -C $out/bin
    chmod +x $out/bin/aspire

    wrapProgram $out/bin/aspire \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ icu openssl zlib ]}

    runHook postInstall
  '';

  meta = {
    description = "The Aspire CLI for managing .NET Aspire projects";
    homepage = "https://github.com/dotnet/aspire";
    license = lib.licenses.mit;
    mainProgram = "aspire";
    platforms = lib.attrNames ridMap;
  };
}
