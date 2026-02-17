# Model Gateway 接続オブジェクト — 日本語ガイド

## 概要

このリポジトリは、**Microsoft Foundry** の AI エージェント（Azure AI Agent Service）が、**サードパーティ製の Model Gateway（モデルゲートウェイ）** を経由して LLM（大規模言語モデル）にアクセスするための **接続オブジェクト** を、Bicep / ARM テンプレートを使ってインフラストラクチャとしてデプロイ（IaC）する仕組みを提供します。

---

## アーキテクチャ全体像

```
┌─────────────────────┐
│  Azure AI Agent      │
│  (Agent Service)     │
│                      │
│  ┌────────────────┐  │
│  │ Connection     │  │  ← Bicep でデプロイされる接続オブジェクト
│  │ Object         │──┼──────────┐
│  └────────────────┘  │          │
└─────────────────────┘          │
                                  ▼
                        ┌─────────────────────┐
                        │  3rd Party Model     │
                        │  Gateway             │
                        │  (例: LiteLLM,       │
                        │   Cloudflare AI GW,  │
                        │   API Gateway 等)    │
                        └────────┬────────────┘
                                 │
                    ┌────────────┼────────────┐
                    ▼            ▼            ▼
              ┌─────────┐ ┌─────────┐ ┌─────────┐
              │ OpenAI  │ │ Anthropic│ │ その他  │
              │ API     │ │ API     │ │ LLM     │
              └─────────┘ └─────────┘ └─────────┘
```

### ポイント

- **Azure AI Agent は直接 LLM を呼ばず、Model Gateway を経由する**
- **接続オブジェクト**が Agent と Gateway の間の「橋渡し」の役割を果たす
- Bicep テンプレートでこの接続オブジェクトを宣言的にデプロイ・管理する

---

## ファイル構成と役割

| ファイル / フォルダ | 役割 |
|---|---|
| `connection-modelgateway.bicep` | **メインの Bicep テンプレート** — 接続オブジェクトをデプロイするエントリポイント |
| `connection-modelgateway.json` | 上記 Bicep をコンパイルした ARM テンプレート（JSON 形式） |
| `modules/modelgateway-connection-common.bicep` | **共通モジュール** — 接続オブジェクトの実際のリソース定義 |
| `modules/modelgateway-connection-common.json` | 共通モジュールの ARM テンプレート版 |
| `samples/parameters-*.json` | **パラメータファイルのサンプル集** — 各認証方式・接続タイプに対応 |
| `ModelGateway-Connection-Objects.md` | 接続オブジェクトの概念説明ドキュメント |
| `modelgateway-setup-guide-for-agents.md` | エージェント向けセットアップガイド |
| `troubleshooting-guide.md` | トラブルシューティングガイド |
| `test_model_gateway_connection.py` | Python による接続テストスクリプト |

---

## Bicep テンプレートの動作詳細

### 1. デプロイの流れ

```
ユーザー
  │
  │ 1. パラメータファイル (samples/*.json) を選択・カスタマイズ
  │
  │ 2. az deployment group create コマンド実行
  │    --template-file connection-modelgateway.bicep
  │    --parameters @samples/parameters-xxx.json
  │
  ▼
connection-modelgateway.bicep (メインテンプレート)
  │
  │ 3. パラメータを受け取り、共通モジュールを呼び出す
  │
  ▼
modules/modelgateway-connection-common.bicep (共通モジュール)
  │
  │ 4. Microsoft Foundry の接続オブジェクト
  │    (Microsoft.MachineLearningServices/workspaces/connections)
  │    をデプロイ
  │
  ▼
Microsoft Foundry ワークスペース内に「接続」が作成される
  │
  │ 5. Agent が接続オブジェクトを参照して
  │    3rd Party Gateway の URL + 認証情報を取得
  │
  ▼
サードパーティ Model Gateway へリクエスト送信
```

### 2. リソースタイプ

デプロイされるリソースは以下の Azure リソースタイプです：

```
Microsoft.MachineLearningServices/workspaces/connections
```

これは Microsoft Foundry（旧 Azure Machine Learning）ワークスペース内に作成される **接続 (Connection)** リソースであり、外部サービスへの接続情報（URL、認証情報、メタデータ）を保持します。

### 3. メインテンプレートの構造 (`connection-modelgateway.bicep`)

メインテンプレートは以下の主要パラメータを受け取ります：

| パラメータ | 説明 |
|---|---|
| `aiFoundryWorkspaceName` / `workspaceName` | Microsoft Foundry ワークスペースの名前 |
| `connectionName` | 接続オブジェクトの名前 |
| `targetUrl` | **サードパーティ Gateway のエンドポイント URL** |
| `authType` | 認証方式（`ApiKey`, `OAuth2`, `AAD`, `CustomAuth` 等） |
| `credentials` | 認証情報（API キー、トークン、OAuth2 設定等） |
| `modelId` / `modelName` | 使用するモデルの識別子 |
| `metadata` | 追加のメタデータ（カスタムヘッダー等） |

メインテンプレートはこれらのパラメータを受け取り、**共通モジュール**にパススルーします。

### 4. 共通モジュールの役割 (`modules/modelgateway-connection-common.bicep`)

共通モジュールが実際のリソース定義を担当し、以下を行います：

- **接続オブジェクトの作成**: `Microsoft.MachineLearningServices/workspaces/connections` リソースを定義
- **カテゴリの設定**: `category: 'ModelGateway'` として、通常の接続と区別
- **認証情報の埋め込み**: 選択された認証方式に応じて、API キー・OAuth2 トークン・カスタム認証情報を設定
- **ターゲット URL の設定**: Gateway のエンドポイント URL を格納
- **メタデータの付与**: モデル ID、API バージョン、カスタムヘッダーなどの追加情報を付与

---

## サポートされる認証方式

各パラメータファイルサンプルは、異なる認証方式に対応しています：

### 1. API キー認証 (`parameters-static.json`)
```
Agent → Connection Object (API Key) → Gateway → LLM
```
- 最もシンプルな方式
- Gateway が API キーで認証を受け付ける場合に使用
- API キーは接続オブジェクト内に安全に格納される

### 2. OAuth2 認証 (`parameters-oauth2.json`)
```
Agent → Connection Object (OAuth2) → Token Endpoint → Gateway → LLM
```
- OAuth2 クライアントクレデンシャルフローを使用
- `clientId`, `clientSecret`, `tokenEndpoint`, `scope` を設定
- Gateway が OAuth2 トークンを要求する場合に使用

### 3. カスタム認証 (`parameters-custom-auth-config.json`)
```
Agent → Connection Object (Custom Headers/Auth) → Gateway → LLM
```
- 独自の認証ヘッダーやトークン形式に対応
- カスタムヘッダーやベアラートークンのプレフィックス等を柔軟に設定可能

### 4. Azure AD (Entra ID) 認証 (`parameters-dynamic.json`)
```
Agent → Connection Object (AAD Token) → Gateway → LLM
```
- Azure AD のマネージド ID やサービスプリンシパルを利用
- Azure ネイティブなセキュリティモデルを活用
- キーのローテーションが不要

### 5. OpenAI 互換接続 (`parameters-openai.json`, `parameters-foundryopenai.json`)
```
Agent → Connection Object (OpenAI Compatible) → Gateway (OpenAI API 互換) → LLM
```
- OpenAI API 互換のエンドポイントを持つ Gateway 向け
- `parameters-foundryopenai.json` は Azure OpenAI Service 経由の場合
- `parameters-foundryazureai.json` は Azure AI モデル推論エンドポイント経由の場合

---

## サードパーティ Gateway の配置パターン

Bicep テンプレートは **Gateway 自体をデプロイするのではなく**、既に稼働している Gateway への **接続情報をデプロイ** します。想定される Gateway の配置パターンは以下の通りです：

### パターン A: 外部ホスト型 Gateway
```
Microsoft Foundry                    外部クラウド / オンプレミス
┌────────────────┐                  ┌─────────────────┐
│ Agent          │                  │ LiteLLM Proxy   │
│   └─Connection─┼──── HTTPS ─────→│ Cloudflare AI GW│
│                │                  │ Kong AI Gateway  │
└────────────────┘                  └─────────────────┘
```

### パターン B: Azure 内ホスト型 Gateway
```
Microsoft Foundry          Azure Container Apps / AKS / VM
┌────────────────┐        ┌─────────────────┐
│ Agent          │        │ Self-hosted      │
│   └─Connection─┼──VNet─→│ Model Gateway   │
│                │        │ (LiteLLM 等)     │
└────────────────┘        └─────────────────┘
```

### パターン C: Azure API Management (APIM) 経由
```
Microsoft Foundry          APIM                  LLM Provider
┌────────────────┐        ┌──────────┐          ┌──────────┐
│ Agent          │        │ Azure    │          │ OpenAI   │
│   └─Connection─┼───────→│ API Mgmt │─────────→│ Anthropic│
│                │        │ (Gateway)│          │ etc.     │
└────────────────┘        └──────────┘          └──────────┘
```

---

## デプロイ手順

### 前提条件

1. **Azure CLI** がインストール済みであること
2. **Microsoft Foundry ワークスペース** が作成済みであること
3. **サードパーティ Model Gateway** が稼働中で、エンドポイント URL と認証情報を把握していること

### デプロイコマンド

```bash
# 1. Azure にログイン
az login

# 2. サブスクリプションを選択
az account set --subscription "<サブスクリプションID>"

# 3. パラメータファイルを編集（サンプルをコピーしてカスタマイズ）
cp samples/parameters-static.json my-parameters.json
# my-parameters.json を編集して実際の値を設定

# 4. デプロイ実行
az deployment group create \
  --resource-group "<リソースグループ名>" \
  --template-file connection-modelgateway.bicep \
  --parameters @my-parameters.json
```

### パラメータファイルの編集例

API キー認証の場合（`parameters-static.json` ベース）：

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "workspaceName": {
      "value": "my-ai-foundry-workspace"
    },
    "connectionName": {
      "value": "my-litellm-gateway"
    },
    "targetUrl": {
      "value": "https://my-gateway.example.com/v1"
    },
    "apiKey": {
      "value": "sk-xxxxxxxxxxxxxxxx"
    }
  }
}
```

---

## 接続オブジェクトが Agent に利用される仕組み

1. **Bicep デプロイにより接続オブジェクトが作成される**
   - ワークスペース内に `ModelGateway` カテゴリの接続が登録される

2. **Agent の作成時に接続を指定する**
   - Agent Service API または SDK で Agent を作成する際に、`connection_id` として接続オブジェクトを指定

3. **Agent がモデルを呼び出す際の動作**
   - Agent は接続オブジェクトからターゲット URL と認証情報を取得
   - 取得した情報を使って Gateway にリクエストを送信
   - Gateway が背後の LLM プロバイダーにリクエストをルーティング
   - レスポンスが Agent に返却される

4. **セキュリティ**
   - API キーや OAuth2 シークレットは Azure のシークレットストアに安全に格納
   - Agent ランタイムが必要時に自動的に取得・注入

---

## テスト

リポジトリには Python テストスクリプト `test_model_gateway_connection.py` が含まれています。接続オブジェクトが正しくデプロイされ、Gateway と通信できるかを検証します。

```bash
# テスト実行例
python test_model_gateway_connection.py --params samples/parameters-static.json --api-key <Your API Key> --deployment-name gpt-5.2
```

---

## トラブルシューティング

詳細は `troubleshooting-guide.md` を参照してください。よくある問題：

| 問題 | 原因 | 対処法 |
|---|---|---|
| 接続オブジェクトが作成されない | ワークスペース名が不正 | `workspaceName` を確認 |
| Gateway に接続できない | ネットワーク / ファイアウォール | VNet 設定・NSG ルールを確認 |
| 認証エラー (401/403) | 認証情報が不正 | API キー / OAuth2 設定を確認 |
| 429 レート制限 | Gateway 側のレート制限 | Gateway のレート設定を調整 |
| モデルが見つからない | モデル ID の不一致 | Gateway 側のモデル名と一致させる |

---

## まとめ

この Bicep テンプレート群は以下の価値を提供します：

1. **IaC（Infrastructure as Code）** による接続管理 — 手動設定を排除し、再現性と監査性を確保
2. **多様な認証方式のサポート** — API キー、OAuth2、Azure AD、カスタム認証に対応
3. **サードパーティ Gateway との疎結合** — Gateway の種類を問わず、統一的な接続モデルを提供
4. **Azure AI Agent Service との統合** — Agent が透過的に Gateway 経由で任意の LLM にアクセス可能

これにより、組織は **単一の Microsoft Foundry 環境から、複数の LLM プロバイダーに安全かつ統一的にアクセス** するインフラストラクチャを宣言的に管理できます。