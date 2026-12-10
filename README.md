# OpenTofu CI Starter

[![OpenTofu CI](https://github.com/ErturkCan/opentofu-ci-starter/actions/workflows/ci.yml/badge.svg)](https://github.com/ErturkCan/opentofu-ci-starter/actions/workflows/ci.yml)

A small OpenTofu module with a usage example, provider mocks, and a GitHub Actions workflow. The module generates a name such as `checkout-api-staging-abc123`. It only uses the Random provider, so it needs no cloud account or credentials.

## Start a project

Use [this template](https://github.com/ErturkCan/opentofu-ci-starter/generate) on GitHub to create your own copy. The module, example, lock files, tests, and CI workflow are included. Update the workflow badge at the top of your copy's README to point at your repository.

## Run locally

Install [OpenTofu](https://opentofu.org/docs/intro/install/). CI uses OpenTofu 1.13.11.

```sh
git clone https://github.com/ErturkCan/opentofu-ci-starter.git
cd opentofu-ci-starter
tofu fmt -check -recursive
tofu init -backend=false -lockfile=readonly
tofu validate
tofu test
```

The tests use a fixed mock suffix and check the default environment, an explicit environment, and rejection of an invalid project name. Initialization downloads the provider plugin. The tests use OpenTofu's mock instead of calling the provider to generate a value.

To run the example with the real Random provider:

```sh
tofu -chdir=examples/basic init -lockfile=readonly
tofu -chdir=examples/basic apply
tofu -chdir=examples/basic output -raw resource_name
```

Approve the apply when prompted. The output has the form `checkout-api-staging-xxxxxx`, with a new six-character suffix on the first apply. The example creates no cloud resources and keeps its state locally. To remove the generated value from that state, run `tofu -chdir=examples/basic destroy` and approve the prompt.

## Maximum name length

Set `max_name_length` for a target with a fixed limit. For example, use `max_name_length = 63` when generating a Kubernetes Service name. The limit covers the project, environment, separators, and six-character suffix. OpenTofu reports how much to shorten the project slug during planning if the name would exceed the limit. Omit the option to keep the default behavior.

## GitHub Actions

CI checks formatting, validates the module and its example, and runs the mock tests on pull requests and pushes to `main`. It also applies the example with the real Random provider in a temporary workspace, verifies the generated name, and destroys the local resource. Run the same check on your current commit with `bash scripts/smoke-example.sh`. You can also run it from **Actions → OpenTofu CI → Run workflow** once the workflow is on your default branch. Public repositories can run this workflow for free on standard GitHub-hosted runners.
