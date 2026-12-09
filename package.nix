{
  lib,
  stdenv,
  fetchurl,
  unzip,
  wrapBuddy ? null,
  libsecret,
}:

let
  version = "0.9.9";

  platformMap = {
    x86_64-linux = { suffix = "linux-x64"; hash = "sha256-w613sEVx50rnZkm72GH7X3SgFn9Wc2Xzn/E/ffCcDi0="; };
    aarch64-linux = { suffix = "linux-arm64"; hash = "sha256-PgEY2Nc3EOXyh66B5r44RI154tx8PFUhovHRH3CMsD4="; };
    x86_64-darwin = { suffix = "darwin-x64"; hash = "sha256-P/QGUL+yLSTqXNc51KnAKk4l0HYyX4p53+n4Sxhn0eI="; };
    aarch64-darwin = { suffix = "darwin-arm64"; hash = "sha256-3Sn6tYbaB0QXPv0BhoC+U0JoNU+KcZsQukTbo8rJAbU="; };
  };

  platform = platformMap.${stdenv.hostPlatform.system}
    or (throw "Unsupported system: ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "coderabbit";
  inherit version;

  src = fetchurl {
    url = "https://cli.coderabbit.ai/releases/${version}/coderabbit-${platform.suffix}.zip";
    hash = platform.hash;
  };

  nativeBuildInputs = [ unzip ] ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapBuddy ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ libsecret ];

  unpackPhase = ''
    unzip $src
  '';

  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 coderabbit $out/bin/coderabbit
    ln -s $out/bin/coderabbit $out/bin/cr
    runHook postInstall
  '';

  meta = with lib; {
    description = "CodeRabbit CLI — AI-powered code review from the command line";
    homepage = "https://coderabbit.ai";
    changelog = "https://docs.coderabbit.ai/changelog";
    license = licenses.unfree;
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
    platforms = builtins.attrNames platformMap;
    mainProgram = "coderabbit";
  };
}
