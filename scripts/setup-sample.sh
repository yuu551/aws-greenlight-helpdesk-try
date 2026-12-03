#!/usr/bin/env bash
# 公式のヘルプデスクのサンプルを取得してセットアップする
# IAM ロール・Lambda・AgentCore Gateway・ロググループを作るので、テスト用アカウントで実行する
set -euo pipefail
: "${GREENLIGHT_DEMO_PROFILE:?GREENLIGHT_DEMO_PROFILE にテスト用アカウントのプロファイル名を設定してください}"

cd ~
base=https://downloads.aws.com/aws-greenlight/plugins/LTS/latest
curl -fsSLO "$base/aws-greenlight-toolkit.zip"
curl -fsSLO "$base/aws-greenlight-toolkit.zip.sha256"
shasum -a 256 -c aws-greenlight-toolkit.zip.sha256
unzip -qo aws-greenlight-toolkit.zip 'aws-greenlight-help-desk-sample/*'

cd ~/aws-greenlight-help-desk-sample/agentcore
aws sts get-caller-identity --profile "$GREENLIGHT_DEMO_PROFILE" --query Arn --output text
# リージョンは us-east-1。変えるときは GREENLIGHT_DEMO_REGION を設定する
./demo.sh setup
