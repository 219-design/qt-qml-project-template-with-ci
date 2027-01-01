#!/bin/bash

set -Eeuxo pipefail # https://vaneyckt.io/posts/safer_bash_scripts_with_set_euxo_pipefail/

# When changing this, check "Installed Simulators" (not just "Installed SDKs") in:
#   https://github.com/actions/runner-images/blob/main/images/macos/macos-15-arm64-Readme.md
#   (or the latest or most relevant Readme)
sudo xcode-select -s "/Applications/Xcode_16.4.0.app"

# Print to CI log.
xcodebuild -version
xcrun simctl list runtimes || true
# Depending on output of `simctl list` line (above), we might be running into:
#   https://github.com/actions/runner-images/issues/12948
#   https://github.com/actions/runner-images/issues/15247

CUR_GIT_ROOT=$(git rev-parse --show-toplevel)

export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1
# Note: perhaps use HOMEBREW_NO_INSTALL_UPGRADE? https://docs.brew.sh/Manpage#environment

# TODO: remove '--overwrite python@3.12' when possible.
#   '--overwrite python@3.12' suddenly became necessary on newer github Mac runner images.
#   This is a github CI homebrew issue, March 2024.
#   https://github.com/actions/runner-images/issues/6817
brew \
  install \
  --overwrite python@3.12 \
     fontconfig \
     gcovr \
     gdbm \
     glib \
     gnu-sed \
     graphviz \
     grep \
     libtool \
     llvm \
     p7zip \
     pcre \
     pcre2 \
     readline \
     sqlite \
     tree \
     x265 \
     xz

"${CUR_GIT_ROOT}"/tools/ci/get_qt_libs_aqt_mac.sh
