{
  lib,
  stdenv,
  fetchurl,
  unzip,
  wrapBuddy ? null,
  libsecret,
}:

let
  version = "1.20261221.1";

  platformMap = {
    x86_64-linux = { suffix = "linux-x64"; hash = "sha256-oNyulT7anFVfnOuo/JfyCWtRo7tH16gCHeB7loZ9La0="; };
    aarch64-linux = { suffix = "linux-arm64"; hash = "sha256-zksvhfMMlI5iDBq3U57wCUtHQHMTa8FYrZnzppUM388="; };
    x86_64-darwin = { suffix = "darwin-x64"; hash = "sha256-sEZdKnp7F8PT0eAOJzmNFJ+hdZVZTPNclD6SsW2uxcc="; };
    aarch64-darwin = { suffix = "darwin-arm64"; hash = "sha256-Umgu5vdWNbguSn9ajwCqSjdQlenzGzW+598WmnsjQBM="; };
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
