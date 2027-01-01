#!/bin/bash

set -Eeuxo pipefail # https://vaneyckt.io/posts/safer_bash_scripts_with_set_euxo_pipefail/

if [[ "$OSTYPE" == "darwin"* ]]; then
  echo "Whoops! There is a SEPARATE script for Mac OSX. This one is linux-specific."
  exit 1
fi

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

# shellcheck disable=SC1091 # rootdirhelper.bash was not specified as input
source "${DIR}/rootdirhelper.bash"

DL_FOLDER=$CUR_GUICODE_ROOT/dl_third_party
if [[ -n ${MYAPP_TEMPLATE_DL_FOLDER_OVERRIDE-} ]]; then
  DL_FOLDER=${MYAPP_TEMPLATE_DL_FOLDER_OVERRIDE}
fi

# --- Other mirrors (for times of trouble) -------
# http://qt-mirror.dannhauer.de/
# http://mirrors.ukfast.co.uk/sites/qt.io
# http://mirror.csclub.uwaterloo.ca/qtproject/

#QTMIRROR='http://mirrors.ocf.berkeley.edu/qt/' # was being slow, 2021-Mar-24
QTMIRROR='http://ftp.fau.de/qtproject'
QTSIXMIRROR='http://ftp.fau.de/qtproject'

pipx install aqtinstall

aqt version # print version in CI log

if [ -d "$DL_FOLDER/Qt_desktop/${MYAPP_QT_VER}/gcc_64/bin" ]; then
    echo "no need to download qt for desktop"
else

  # If we are doing Qt6, or if this is CI (which wants both)...
  if [[ -z ${MYAPP_TEMPLATE_QT5-} || -n ${UTILS_WE_ARE_RUNNING_IN_CI-} ]]; then
    # https://github.com/miurahr/aqtinstall/issues/126 "Installing smaller subset of the libraries"
    aqt install-qt --base "${QTSIXMIRROR}" --outputdir "$DL_FOLDER/Qt_desktop" \
     linux desktop "${MYAPP_QT_VER}" --modules \
     qtconnectivity \
     qtimageformats \
     qt5compat
  fi

  # If we are doing Qt5, or if this is CI (which wants both 5 and 6)...
  if [[ -n ${MYAPP_TEMPLATE_QT5-} || -n ${UTILS_WE_ARE_RUNNING_IN_CI-} ]]; then
    # https://github.com/miurahr/aqtinstall/issues/126 "Installing smaller subset of the libraries"
    aqt install-qt --base "${QTMIRROR}" --outputdir "$DL_FOLDER/Qt_desktop" \
     linux desktop 5.15.0 --archives \
     icu \
     qtbase \
     qtconnectivity \
     qtdeclarative \
     qtgraphicaleffects \
     qtimageformats \
     qtquickcontrols \
     qtquickcontrols2 \
     qtsvg \
     qttools

    # we still need qt6 in order to execute qmlfmt.
    # https://github.com/miurahr/aqtinstall/issues/126 "Installing smaller subset of the libraries"
    #
    # However, note that this is "frozen" at 6.10.2, because we do not plan to
    # support Qt5 CI jobs much longer, and do not want to upgrade qmlfmt to match the latest
    # Qt6, because qmlfmt is also "frozen" and deprecated (for our purposes).
    # (On our Qt6 CI jobs we use qmlformat instead of qmlfmt.)
    aqt install-qt --base "${QTMIRROR}" --outputdir "$DL_FOLDER/Qt_desktop" linux desktop 6.10.2 --modules \
     qt5compat
  fi

fi
