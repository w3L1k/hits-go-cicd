#!/usr/bin/env bash
set -euo pipefail
install_tool() {
  local name=$1 url=$2 digest=$3
  curl -fsSL --retry 3 "$url" -o "$RUNNER_TEMP/$name.tar.gz"
  echo "$digest  $RUNNER_TEMP/$name.tar.gz" | sha256sum -c -
  tar -xzf "$RUNNER_TEMP/$name.tar.gz" -C "$RUNNER_TEMP" "$name"
}
case "$1" in
  sbom)
    install_tool syft https://github.com/anchore/syft/releases/download/v1.58.0/syft_1.58.0_linux_amd64.tar.gz 8bf6b1b9f1cd0b9eaca595f8f4b45f5d2815850a5b0f78d31fac0023772d24e8
    ;;
  quality)
    install_tool actionlint https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_linux_amd64.tar.gz 8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8
    ;;
  security)
    install_tool gosec https://github.com/securego/gosec/releases/download/v2.31.0/gosec_2.31.0_linux_amd64.tar.gz 2b7a0a078ae4a524459181d8eec8fb993a171c6038ffc9c0b3e8d2223f0e5cf0
    install_tool gitleaks https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz 551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
    ;;
  *) exit 2 ;;
esac
