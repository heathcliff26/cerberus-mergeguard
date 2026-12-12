#!/bin/bash

set -e

base_dir="$(dirname "${BASH_SOURCE[0]}" | xargs realpath | xargs dirname)"
dist_dir="${base_dir}/dist"

CI_COMMIT_SHA="$(git rev-parse HEAD)"
export CI_COMMIT_SHA

echo "Building releaser artifacts with goreleaser"
goreleaser release --skip=announce,archive,publish,validate --clean

echo "Moving release artifacts to top level of dist directory"
artifacts="$(cat "${dist_dir}/artifacts.json" | jq -r -c '.[]')"
echo "${artifacts}" | while read -r artifact; do
    if [ "$(echo "${artifact}" | jq -r '.name')" != "cerberus-mergeguard" ]; then
        continue
    fi

    path="${base_dir}/$(echo "${artifact}" | jq -r '.path')"
    goarch="$(echo "${artifact}" | jq -r '.goarch')"
    id="$(echo "${artifact}" | jq -r '.extra.ID')"

    if [ "${id}" == "dynamic" ]; then
        mv "${path}" "${dist_dir}/cerberus-mergeguard-${goarch}"
    else
        mv "${path}" "${dist_dir}/cerberus-mergeguard-${goarch}-${id}"
    fi
    path="$(dirname "${path}")"
    rm -r "${path}"
done


echo "Cleaning up dist directory"
rm -r "${dist_dir}/artifacts.json" "${dist_dir}/config.yaml" "${dist_dir}/metadata.json"
