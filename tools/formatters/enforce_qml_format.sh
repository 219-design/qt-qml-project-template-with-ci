#!/bin/bash

#
# Copyright (c) 2020, 219 Design, LLC
# See LICENSE.txt
#
# https://www.219design.com
# Software | Electrical | Mechanical | Product Design
#

set -Eeuxo pipefail # https://vaneyckt.io/posts/safer_bash_scripts_with_set_euxo_pipefail/

echo "Reading first argument. Path to folder holding C sources."
FOLDER_UNDER_FORMAT_CONTROL=$1
shift 1

only_report=0
if [[ -n ${1-} ]]; # the presence of ANY second arg makes this 'C.I.' mode (no editing files)
then
    only_report=1
fi

THISDIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
# shellcheck disable=SC1091 # rootdirhelper.bash was not specified as input
source "${THISDIR}/../ci/rootdirhelper.bash"
# shellcheck disable=SC1091 # utils.bash was not specified as input
source "${THISDIR}/../ci/utils.bash" # for terminal colorization

if [[ -n ${MYAPP_TEMPLATE_QT5-} ]]; then
  # shellcheck disable=SC2154 # u_red and u_resetcolor come from utils.bash
  echo "${u_red}THE CURRENT VERSION OF THIS SCRIPT REQUIRES Qt 6 (SIX)!${u_resetcolor}"
  echo "(You can grab an older version from git version control if you need it for Qt5.)"
  if [[ -n ${UTILS_WE_ARE_RUNNING_IN_CI-} ]]; then
    # Allow CI to pass (on Qt5 jobs we simply skip qml formatter enforcement check).
    exit 0
  else
    exit 1
  fi
fi

DL_FOLDER=${CUR_GUICODE_ROOT}/dl_third_party
if [[ -n ${MYAPP_TEMPLATE_DL_FOLDER_OVERRIDE-} ]]; then
  DL_FOLDER=${MYAPP_TEMPLATE_DL_FOLDER_OVERRIDE}
fi

if [[ "$OSTYPE" == "darwin"* ]]; then
  QT_HOST_DIR=macos
else
  QT_HOST_DIR=gcc_64
fi

qml_formatter="${DL_FOLDER}/Qt_desktop/${MYAPP_QT_VER}/${QT_HOST_DIR}/bin/qmlformat"

MY_FMT_EXTRAARGS=" -w 2 --semicolon-rule essential --column-width 94 "

check_format() {
  if [ "$only_report" != 0 ]; then
      while read -r fl; do
          echo checking format of "$fl"
          set +x
          # shellcheck disable=SC2086 # intentionally unquoted args (we want splitting)
          result=$("$qml_formatter" "$fl" ${MY_FMT_EXTRAARGS})

          set +e
          diff <(echo "$result") <(cat "${fl}")
          diff_rslt=$?
          set -Eeuxo pipefail
          # per 'man diff': Exit status is 0 if inputs are the same
          # If someone disables 'set -e', then explicitly fail here regardless:
          if [ $diff_rslt != 0 ]; then #echo early termination at $LINENO; return 255; fi
              # https://stackoverflow.com/a/34066473/10278 (find string in bash array)
              # shellcheck disable=SC2068 # intentionally unquoted
              if echo ${the_exclusions[@]} | grep -q -w "$fl"; then
                echo "INTENTIONAL FORGIVENESS OF $fl"
              else
                # If someone disables 'set -e', then explicitly fail here regardless:
                echo "You need to qmlfmt this file:"
                echo "$fl"
                return 1
              fi
          fi
      done

      return 0
  fi

  while read -r fl; do
      echo "$fl"

      # https://stackoverflow.com/a/34066473/10278 (find string in bash array)
      # shellcheck disable=SC2068 # intentionally unquoted
      if echo ${the_exclusions[@]} | grep -q -w "$fl"; then
        echo "INTENTIONAL EXLUSION OF $fl"
      else
        # shellcheck disable=SC2086 # intentionally unquoted args (we want splitting)
        "$qml_formatter" -i "$fl" ${MY_FMT_EXTRAARGS}
      fi
  done
}

if [ -f "${THISDIR}/enforce_qml_format.exclusions" ]; then
  # shellcheck disable=SC2207 # intentionally unquoted
  the_exclusions=($(awk -F= '{print $0}' "${THISDIR}/enforce_qml_format.exclusions"))
else
  the_exclusions=()
fi

cd "$FOLDER_UNDER_FORMAT_CONTROL"
top_level_dirs=(*/)

for dir in "${top_level_dirs[@]}"; do
  if [ -f "${dir}/.git" ]; then
      echo "Refusing to format ${dir} - it appears to be a submodule."
  elif [ -f "${dir}/.do_not_format" ]; then
      echo "Refusing to format ${dir} - you marked it .do_not_format"
  else
    # Note: `-type f` to skip symlinks.
    # Note: leaving the '-o' construct for future expansion guidance (we might want .js files):
    find "${dir%/}" \
         \( -name '*.qml' \
         -o -name '*.qml' \) \
         -type f \
         | check_format
  fi
done

echo 'We assume this was run with '\''set -e'\'' (look at upper lines of this script).'
echo 'Assuming so, then getting here means:'
echo 'SUCCESS'
