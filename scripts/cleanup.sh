#!/usr/bin/env bash
# サンプルを削除し、Greenlight が作った確認結果用の S3 バケットも空にして削除する
set -euo pipefail
: "${GREENLIGHT_DEMO_PROFILE:?GREENLIGHT_DEMO_PROFILE にサンプルを作ったプロファイル名を設定してください}"
profile="$GREENLIGHT_DEMO_PROFILE"
sample=~/aws-greenlight-help-desk-sample/agentcore

# teardown が demo-state.json を消す前に、サンプルを作ったリージョンを読んでおく
region="${GREENLIGHT_DEMO_REGION:-us-east-1}"
if [ -f "$sample/demo-state.json" ]; then
  region=$(jq -r --arg r "$region" '.region // $r' "$sample/demo-state.json")
fi

# Gateway・Policy Engine・Lambda・IAM ロール・ロググループ・ダッシュボードを削除する
(cd "$sample" && ./demo.sh teardown --yes)

account=$(aws sts get-caller-identity --profile "$profile" --query Account --output text)
bucket="greenlight-results-${account}-${region}"
s3=(aws s3api --profile "$profile" --region "$region")

if ! "${s3[@]}" head-bucket --bucket "$bucket" 2>/dev/null; then
  echo "$bucket はありません"
  exit 0
fi

# Greenlight が作ったバケットか、タグで確かめてから消す
purpose=$("${s3[@]}" get-bucket-tagging --bucket "$bucket" \
  --query "TagSet[?Key=='greenlight:purpose'].Value" --output text 2>/dev/null || true)
if [ "$purpose" != "simulation-results" ]; then
  echo "greenlight:purpose タグがないので削除しません: $bucket" >&2
  exit 1
fi

# バージョニングが有効なので、全バージョンと削除マーカーを消してからバケットを消す
while :; do
  objects=$("${s3[@]}" list-object-versions --bucket "$bucket" --max-items 500 \
    --query '{Objects: [Versions, DeleteMarkers][][].{Key: Key, VersionId: VersionId}}' --output json)
  [ "$(jq '.Objects | length' <<<"$objects")" = "0" ] && break
  "${s3[@]}" delete-objects --bucket "$bucket" \
    --delete "$(jq -c '{Objects: .Objects, Quiet: true}' <<<"$objects")" >/dev/null
done
"${s3[@]}" delete-bucket --bucket "$bucket"
echo "$bucket を削除しました"
