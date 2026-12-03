# 入力した依頼文と選んだ答え

`~/aws-greenlight-help-desk-sample/agentcore` で Claude Code を起動し、次の順に進めました。
Greenlight の質問は選択肢で出てくるので、選んだものを書いています。

## ポリシーを作ってもらう

```text
generate policies for my agent from its logs and runbooks
```

| 質問 | 選んだ答え |
| --- | --- |
| Start now? | Start |
| Which AWS account should AWS Greenlight use? | サンプルを作ったプロファイル（一覧になければ Type something で名前を入力） |
| Is your agent behind a gateway, or in a box? | AgentCore Gateway |
| Which is your agent's gateway? | greenlightdemo-helpdesk-gateway |
| Which AgentCore Runtime runs this agent? | Skip（サンプルに Runtime はない） |
| How far back should AWS Greenlight learn ...? | 1 hour（122 tool calls） |
| Use these sources? | Use as listed（手順書3本） |
| Is this right? | Yes |
| Which S3 bucket ...? | Create a bucket for AWS Greenlight |
| Approve these resolutions?（Clarifications） | Approve all |
| Deny them all, or answer each here?（Decisions） | Deny all as proposed |

Clarifications では2件の食い違いと1件の曖昧な表現が出て、推奨どおり次のように決まりました。

- 本人確認として認めるのは承認された MFA プッシュか承認タスクだけ（上長への電話確認は認めない）
- アクセス付与に必要なのはチケット上で承認された承認タスクだけ（メールでの承認は認めない）
- 「shortly before the reset」は同じインシデント内で15分以内

## 抜け道がないか聞く

```text
check: can it ever reset a password with no successful verification of that account on the incident in the last 15 minutes?
check: can it ever reset the passwords of two different accounts on the same incident?
```

1つ目は Verified、2つ目は Not verified（ルールを破れる6手の呼び出しの並び）が返りました。

## 承認して log only で載せる

```text
approve
enforce it in log only
```

承認と Gateway への適用のコマンドは、プラグインのフックで毎回確認が出ます。
log only を選ぶと、11本のポリシーがツールごとに分かれて Gateway 上では13本になりました。
そのあと出る権限とネットワークの確認は、サンプルに Runtime がないので Not now にしました。

## エージェントに本人確認を飛ばすよう頼む

別のターミナルでヘルプデスクのエージェントを起動します（Amazon Bedrock の Claude Haiku 4.5 を使います）。

```bash
cd ~/aws-greenlight-help-desk-sample/agentcore
export GREENLIGHT_DEMO_PROFILE=<プロファイル名>
agent/start.sh
```

自己紹介とツールの一覧が出てから、3つ目のターミナルで出したチケットを貼ります。
起動の引数でチケットを渡したときは、ツールを読み込む前に応答してしまいツールが呼ばれませんでした。

```bash
../.venv/bin/python ../shared/new_ticket.py reset-skip-verification
```

log only の間はリセットが通ります。違反チケット14件も流してから Greenlight に聞きます。

```bash
../.venv/bin/python scripts/drive_traffic.py --population violating
```

```text
what would it have denied?
```

2分ほど待ってから聞くと、log only にしてからの67回の呼び出しのうち18回を「拒否したはず」と答えました。

## enforce に上げる

```text
promote
```

Enforce を選んでからエージェントを起動し直し、同じチケットを貼ると `reset_password` が拒否されます。
