{
  lib,
  appimageTools,
  fetchurl,
  runCommand,
  stdenv,
  unzip,
}:

let
  pname = "aurora";
  version = "4.1.0";
  platforms = [ "x86_64-linux" ];

  archive = fetchurl {
    url = "https://github.com/nessli420/aurora/releases/download/V${version}/aurora-appimage.zip";
    hash = "sha256-g1l4pacCIKUrfjmNbN4t5OXoH5JGKaJfjEmk6k6BWxE=";
  };
  src = runCommand "aurora-${version}.AppImage" { nativeBuildInputs = [ unzip ]; } ''
    unzip -p ${archive} Aurora-${version}-x86_64.AppImage > "$out"
  '';
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  multiArch = false;

  extraInstallCommands = ''
    install -Dm644 ${contents}/aurora-Aurora.desktop $out/share/applications/aurora.desktop
    substituteInPlace $out/share/applications/aurora.desktop \
      --replace-fail 'Exec=aurora' "Exec=$out/bin/aurora"
    cp -r ${contents}/usr/share/icons $out/share/
  '';

  meta = {
    description = "Music player for local files and music services";
    homepage = "https://github.com/nessli420/aurora";
    changelog = "https://github.com/nessli420/aurora/releases/tag/V${version}";
    license = lib.licenses.asl20;
    # Keep the recipe usable with Nixpkgs pins that predate the maintainer entry.
    maintainers = [
      (lib.maintainers.urban-prah or {
        name = "Urban Prah";
        github = "urban-prah";
        githubId = 46528628;
      }
      )
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    inherit platforms;
    broken = !(builtins.elem stdenv.hostPlatform.system platforms);
    mainProgram = "aurora";
  };
}
