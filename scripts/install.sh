#!/usr/bin/env bash
# AWS Greenlight を Claude Code に入れ、Dogwood CLI 1.1.0 をビルドする
set -euo pipefail

# インストーラーが見つけたコーディングエージェントのうち、Claude Code だけに入れる
curl -fsSL https://downloads.aws.com/aws-greenlight/plugins/LTS/latest/install.sh | bash -s -- --yes --agents claude

# Dogwood CLI はインストーラーに含まれないので Rust でビルドする
rustup toolchain install 1.97.1
cargo +1.97.1 install --locked --root ~/policy-builder-deps dogwood-cli@1.1.0
~/policy-builder-deps/bin/dogwood --version
