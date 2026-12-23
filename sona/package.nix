# Creative Adults X for Sona and other Linux systems,
# packaged with Nix. Uses the ready-built Linux version
# (CreativeAdultsX-Linux.tar.gz, made with "nvgt -c -plinux creative_adults_x.nvgt"), and
# gives it the libraries it needs. Speech goes to the running screen reader:
# Linda answers the Orca speak service the program uses, and so does Orca.
# With no screen reader running, it speaks through speech-dispatcher.
{ lib, stdenv, fetchurl, makeWrapper, bundle ? null
, dbus, libarchive, libx11, libxext, libxcursor, libxi, libxrandr, libxfixes
, libxscrnsaver, libxrender, libxinerama, libxkbcommon, wayland, libGL
, libpulseaudio, alsa-lib, pipewire, speechd-minimal, udev, libdecor }:

let
  version = "1.0.0";
  libs = [ dbus.lib libarchive.lib libx11 libxext libxcursor libxi libxrandr
    libxfixes libxscrnsaver libxrender libxinerama libxkbcommon wayland libGL
    libpulseaudio alsa-lib pipewire speechd-minimal udev.out libdecor ];
in stdenv.mkDerivation {
  pname = "creative-adults-x";
  inherit version;
  src = if bundle != null then bundle else fetchurl {
    url = "https://github.com/jhdrummer3/creative-adults-x/releases/download/v${version}/CreativeAdultsX-Linux.tar.gz";
    hash = "sha256-iUWdz7mIUVH8TNS+HAgMftq3ZcVxCmjr/VVcA9HmPL0=";
  };
  sourceRoot = ".";
  nativeBuildInputs = [ makeWrapper ];
  # The program keeps its script at the end of the program file: leave it whole.
  dontStrip = true;
  dontPatchELF = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/creative-adults-x $out/bin $out/share/applications
    cp -r CreativeAdultsX sounds fonts README.txt $out/share/creative-adults-x/
    chmod +x $out/share/creative-adults-x/CreativeAdultsX
    makeWrapper $out/share/creative-adults-x/CreativeAdultsX $out/bin/creative-adults-x \
      --chdir $out/share/creative-adults-x \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath libs}
    install -m644 ${./creative-adults-x.desktop} $out/share/applications/creative-adults-x.desktop
    runHook postInstall
  '';
  meta = {
    description = "Naughty talking party games, brewing lessons, a bar and a casino, for adults only";
    homepage = "https://github.com/jhdrummer3/creative-adults-x";
    license = lib.licenses.agpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "creative-adults-x";
  };
}
