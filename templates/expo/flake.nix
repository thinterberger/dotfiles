{
  description = "Expo development shell with Android SDK and emulator (no Android Studio)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          android_sdk.accept_license = true;
        };
      };

      # Versions for Expo SDK 58 (React Native 0.88). When upgrading Expo, compare with
      # node_modules/react-native/gradle/libs.versions.toml. The SDK is read-only, so
      # Gradle cannot download a version that is missing here.
      buildToolsVersion = "37.0.0";

      androidSdk = (pkgs.androidenv.composeAndroidPackages {
        # 37.0 to compile, 36 for the emulator. Use exact versions: "37" and "latest"
        # silently yield no system image.
        platformVersions = [ "37.0" "36" ];
        # 36.0.0 is the default of the Android Gradle Plugin, used by some libraries.
        buildToolsVersions = [ buildToolsVersion "36.0.0" ];
        includeNDK = true;
        ndkVersions = [ "27.1.12297006" ];
        cmakeVersions = [ "3.22.1" ];
        includeEmulator = true;
        includeSystemImages = true;
        systemImageTypes = [ "google_apis" ];
        abiVersions = [ "x86_64" ];
        toolsVersion = null;
      }).androidsdk;
    in
    {
      devShells.${system}.default = pkgs.mkShell rec {
        packages = [
          androidSdk
          pkgs.nodejs_24
          pkgs.jdk17
        ];

        JAVA_HOME = pkgs.jdk17.home;
        ANDROID_HOME = "${androidSdk}/libexec/android-sdk";

        # Use the patched aapt2 from the SDK (the one Gradle downloads does not run on
        # NixOS) and do not try to install missing SDK packages.
        GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${ANDROID_HOME}/build-tools/${buildToolsVersion}/aapt2 -Dorg.gradle.project.android.builder.sdkDownload=false";
      };
    };
}
