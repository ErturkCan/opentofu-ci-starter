# OpenTofu CI Starter

[![OpenTofu CI](https://github.com/ErturkCan/opentofu-ci-starter/actions/workflows/ci.yml/badge.svg)](https://github.com/ErturkCan/opentofu-ci-starter/actions/workflows/ci.yml)

A small OpenTofu module with a usage example, provider mocks, and a GitHub Actions workflow. The module generates a name such as `checkout-api-staging-abc123`. It only uses the Random provider, so it needs no cloud account or credentials.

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

## GitHub Actions

CI checks formatting, validates the module and its example, and runs the mock tests on pull requests and pushes to `main`. Public repositories can run this workflow for free on standard GitHub-hosted runners.
