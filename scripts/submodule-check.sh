#!/usr/bin/env bash

# This script checks that submodules to the same repository are pinned to the
# same commits.

set -o errexit
set -o nounset
set -o pipefail
#set -o xtrace

cd "$(git rev-parse --show-toplevel)"

if [ ! -f '.gitmodules' ] ; then
  echo 'No .gitmodules file; nothing to check'
  exit 0
fi

status=0
declare -A shas

while read -r key url ; do
  name="${key#submodule.}"
  name="${name%.url}"
  path="$(git config -f .gitmodules --get "submodule.${name}.path")"
  sha="$(git ls-tree HEAD -- "${path}" | awk '$2 == "commit" { print $3 }')"
  if [[ -v shas["${url}"] ]] ; then
    if [ "${shas["${url}"]}" != "${sha}" ] ; then
      echo "::error::Submodules not pinned to same commit: ${url}"
      status=1
    fi
  else
    shas["${url}"]="${sha}"
  fi
done < <(git config -f .gitmodules --get-regexp '^submodule\..*\.url$')

if [ "${status}" -eq 0 ] ; then
  echo "Submodules with same URL have same commit"
fi
exit "${status}"
