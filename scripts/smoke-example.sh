#!/usr/bin/env bash
set -euo pipefail

repo_root=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
workspace=$(mktemp -d "${TMPDIR:-/tmp}/opentofu-smoke.XXXXXX")
example_dir="$workspace/examples/basic"

export TF_DATA_DIR="$workspace/.terraform"
export TF_WORKSPACE=default

cleanup() {
  local status=$?

  if [[ -f "$example_dir/terraform.tfstate" ]]; then
    local remaining
    if ! tofu -chdir="$example_dir" destroy -input=false -auto-approve -no-color; then
      status=1
    elif ! remaining=$(tofu -chdir="$example_dir" state list) || [[ -n "$remaining" ]]; then
      printf 'The example state could not be verified empty after destroy.\n' >&2
      status=1
    fi
  fi

  rm -rf -- "$workspace"
  exit "$status"
}
trap cleanup EXIT

# Use a clean copy of the commit so local state and variable files cannot affect the smoke test.
git -C "$repo_root" archive HEAD | tar -xf - -C "$workspace"

tofu -chdir="$example_dir" init -input=false -lockfile=readonly
tofu -chdir="$example_dir" validate
tofu -chdir="$example_dir" apply -input=false -auto-approve -no-color

name=$(tofu -chdir="$example_dir" output -raw resource_name)
if [[ ! "$name" =~ ^checkout-api-staging-[a-z0-9]{6}$ ]]; then
  printf 'Unexpected example resource_name: %s\n' "$name" >&2
  exit 1
fi
printf 'Verified resource_name: %s\n' "$name"
