# AWS Greenlight をヘルプデスクのサンプルで試す

AWS Greenlight（プレビュー）に手順書とツール呼び出しの記録を渡して、AgentCore Gateway 向けのポリシーを作ってもらう手順です。
log only で様子を見てから enforce に上げ、エージェントが本人確認なしのパスワードリセットで止められるところまで確かめます。

ヘルプデスクのサンプル本体は AWS Content（AWS Intellectual Property License）なので、このリポジトリには含めていません。
スクリプトが公式の配布元から取得します。

## 前提

- Mac か Linux（Windows は未対応）
- [Rust](https://rustup.rs)（Dogwood CLI のビルドに使う）と jq
- Claude Code（Kiro と Codex でも動きますが、ここでは Claude Code で確かめています）
- テスト用の AWS アカウントと、管理者権限のある AWS CLI のプロファイル
  - サンプルが IAM ロール・Lambda・AgentCore Gateway を作るためです
  - 管理者権限があれば、公式手順にある Greenlight 用の IAM ポリシーの付与は省けます
- エージェントを動かす場合は、同じアカウントの us-east-1 で Amazon Bedrock の Claude Haiku 4.5 が使えること

確かめたバージョンは次のとおりです。

| 項目 | バージョン |
| --- | --- |
| AWS Greenlight for Agents | 0.2.1 |
| Dogwood CLI | 1.1.0 |
| Claude Code | 2.1.321（Claude Opus 5.5） |
| リージョン | us-east-1 |

## 手順

```bash
# Greenlight を Claude Code に入れ、Dogwood CLI をビルドする
bash scripts/install.sh

# サンプルを取得してセットアップする（7分ほど）
export GREENLIGHT_DEMO_PROFILE=<プロファイル名>
bash scripts/setup-sample.sh
```

続いて、サンプルのフォルダで新しく Claude Code を起動して依頼します。

```bash
cd ~/aws-greenlight-help-desk-sample/agentcore
claude
```

```text
generate policies for my agent from its logs and runbooks
```

選んだ答えと、その後に入力した依頼文は [prompts.md](prompts.md) にまとめています。
提案ができるまで20分ほどかかりました。

Greenlight が書いたポリシーの例は [examples/policy.dw](examples/policy.dw) です（Gateway の ARN は伏せています）。
提案はコーディングエージェントのモデルが書くので、同じ手順でも内容が変わることがあります。

## 後片付け

```bash
export GREENLIGHT_DEMO_PROFILE=<プロファイル名>
bash scripts/cleanup.sh
```

サンプルの teardown で Gateway・Policy Engine・Lambda・IAM ロール・ロググループ・Greenlight のダッシュボードを削除し、Greenlight が作った確認結果用の S3 バケット（`greenlight-results-<アカウントID>-<リージョン>`）も全バージョンを消してから削除します。
バケットは `greenlight:purpose` タグを確かめてから消します。

Claude Code の Greenlight プラグインも外す場合は次を実行します。

```bash
claude plugin uninstall greenlight-for-agents@aws-greenlight
claude plugin marketplace remove aws-greenlight
```

## 参考

- [AWS Greenlight for Agents ユーザーガイド](https://docs.aws.amazon.com/greenlight/latest/userguide/what-is-greenlight.html)
- [Add your first policies to an AI agent](https://docs.aws.amazon.com/greenlight/latest/userguide/getting-started.html)
