#!/bin/bash

if [ "${BASH_SOURCE[0]}" -ef "$0" ]
then
    echo "Hey, you should source this script, not execute it!"
    exit 1
fi

THISDIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
# shellcheck disable=SC1091 # rootdirhelper.bash was not specified as input
source "${THISDIR}/tools/ci/rootdirhelper.bash"

DL_FOLDER_ANDROID=$DL_FOLDER/android_kits

# Note: 30.0.16248370 is also known as Android NDK r30.
# Qt 6.12.0 for Android is built with NDK r30, and Qt recommends that apps
# use the same NDK version (to avoid missing-symbol errors), per:
#  https://doc.qt.io/qt-6.12/supported-platforms.html
#  https://doc.qt.io/qt-6.12/android-configure-dev-environment.html
#  https://doc.qt.io/qt-6.12/android-building.html

export ANDROID_SDK_ROOT=$DL_FOLDER_ANDROID
export ANDROID_NDK_ROOT=$DL_FOLDER_ANDROID/ndk/30.0.16248370/

export PATH="$DL_FOLDER/Qt_desktop/${MYAPP_QT_VER}/android_armv7/bin/:$PATH"
