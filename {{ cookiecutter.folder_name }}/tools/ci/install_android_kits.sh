#!/bin/bash

set -Eeuxo pipefail # https://vaneyckt.io/posts/safer_bash_scripts_with_set_euxo_pipefail/

THISDIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
source "${THISDIR}/rootdirhelper.bash"

DL_FOLDER=$CUR_GUICODE_ROOT/dl_third_party/android_kits

mkdir -p $DL_FOLDER


pushd $DL_FOLDER >& /dev/null
  # Android SDK Command-line Tools 24.0. The expected SHA-1 comes from Google's
  # SDK repository manifest (what sdkmanager itself uses to verify downloads):
  #   https://dl.google.com/android/repository/repository2-4.xml
  # search for: <remotePackage path="cmdline-tools;24.0">  (Google publishes only SHA-1 there)
  #
  # Read the checksum into a variable first, so that 'set -e' stops the script
  # right here if the .sha1 file is missing.
  expected_sha1=$(cat "${THISDIR}/commandlinetools-linux-17093898_latest.zip.sha1")
  wget https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip
  echo "${expected_sha1} commandlinetools-linux-17093898_latest.zip" | sha1sum --check

  # unzips into: cmdline-tools/bin/sdkmanager
  unzip commandlinetools-linux-17093898_latest.zip

  # in general we still want pipefail, but 'yes'/pipefail is misbehaving specifically on the GitHub CI runner
  # (another reference on pipefail and SIGPIPE: http://www.pixelbeat.org/programming/sigpipe_handling.html)
  set +o pipefail
  yes | cmdline-tools/bin/sdkmanager --sdk_root=$PWD "platforms;android-37.0" \
    || test $? -eq 141 # ignoring the pipefail caused by 'yes' https://stackoverflow.com/a/33026977/10278

  yes | cmdline-tools/bin/sdkmanager --sdk_root=$PWD "build-tools;37.0.0" \
    || test $? -eq 141 # ignoring the pipefail caused by 'yes' https://stackoverflow.com/a/33026977/10278

  # Note: 30.0.16248370 is also known as Android NDK r30.
  # Qt 6.12.0 for Android is built with NDK r30, and Qt recommends that apps
  # use the same NDK version (to avoid missing-symbol errors), per:
  #  https://doc.qt.io/qt-6.12/supported-platforms.html
  #  https://doc.qt.io/qt-6.12/android-configure-dev-environment.html
  #  https://doc.qt.io/qt-6.12/android-building.html
  yes | cmdline-tools/bin/sdkmanager --sdk_root=$PWD "ndk;30.0.16248370" \
    || test $? -eq 141 # ignoring the pipefail caused by 'yes' https://stackoverflow.com/a/33026977/10278

  # restore pipefail now that we are done with 'yes' (btw: yes is used to accept the license prompt)
  set -Eeuxo pipefail

popd >& /dev/null
