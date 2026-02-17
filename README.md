# Bring Your Own AI Gateway to Foundry (プレビュー)

> **🚀 エンタープライズ AI 統合**  
> 既存的 AI モデルゲートウェイを Foundry と接続し、強力なエージェント機能を活用しながら制御を維持します。

## 📋 目次

- [はじめに](#-はじめに)
- [アーキテクチャの概要](#-アーキテクチャの概要)
- [接続カテゴリ](#-接続カテゴリ)
- [現在の制限事項](#-現在の制限事項)
- [前提条件](#-前提条件)
- [クイックスタート](#-クイックスタート)
- [リソースとリンク](#-リソースとリンク)

---

## 🌟 はじめに

Foundry の **Bring Your Own AI Gateway** 機能を使用すると、組織はエンタープライズゲートウェイの背後でホストされている AI モデルを Foundry プラットフォーム内で直接接続して使用できます。この機能により、モデルエンドポイントの制御を維持しながら、Foundry のエージェント機能を活用できます。

### 🎯 接続タイプの選択

**ゲートウェイに適した接続タイプを選択してください:**

| ゲートウェイタイプ | 接続タイプ | 使用すべき状況 | セットアップガイド |
|-------------------|------------|----------------|-------------------|
| **🏢 Azure API Management** | APIM 接続 | ゲートウェイとして Azure API Management サービスを直接使用している場合 | [APIM セットアップ](./apim/) |
| **🌐 その他のゲートウェイ** | ModelGateway 接続 | その他のゲートウェイ（セルフホスト、サードパーティ、またはカスタムソリューション）を使用している場合 | [ModelGateway セットアップ](./model-gateway/) |

> **💡 クイック判断**: 
> - **Azure API Management サービス** → **APIM 接続** を使用
> - **それ以外すべて** (Kong, MuleSoft, カスタムゲートウェイなど) → **ModelGateway 接続** を使用

### 💡 主な利点

| 利点 | 説明 |
|------|------|
| **🔒 制御の維持** | 既存のエンタープライズインフラストラクチャの背後でモデルエンドポイントを安全に保つ |
| **🏢 エンタープライズ統合** | 既存のゲートウェイへの投資とセキュリティポリシーを活用する |
| **🔐 安全なアクセス** | モデルを公開することなく使用するインテリジェントエージェントを構築する |
| **📊 ガバナンス** | AI モデルへのアクセスに対して組織のコンプライアンスとガバナンス要件を適用する |

> [!IMPORTANT]
> **プレビューステータス**: この機能は現在プレビュー段階であり、破壊的な変更が行われる可能性があります。

---

## 🏗️ アーキテクチャの概要

Foundry のゲートウェイ統合は、さまざまなエンタープライズゲートウェイシナリオに対応する柔軟なアーキテクチャをサポートしています。**Agents Service は構成された接続を使用してモデルゲートウェイと対話し**、エンタープライズインフラストラクチャを通じて AI モデルに安全にアクセスします。

### 🔄 通信フロー

#### 1️⃣ 構成フロー (一度だけのセットアップ)

```mermaid
%%{init: {'theme':'base', 'themeVariables': {'fontSize': '16px'}}}%%
graph TD
    A[👤 管理者] -->|作成と構成| C[🔧 Foundry 接続<br/>APIM or ModelGateway]
    
    C --> D[🌐 ゲートウェイエンドポイント]
    D --> D1[🔗 ベース URL/エンドポイント]
    D --> D2[📌 API バージョン]
    D --> D3[🏷️ カスタムヘッダー]
    
    C --> E[🔑 認証]
    E --> E1[🔐 API キー]
    E --> E2[🛡️ OAuth 2.0]
    E --> E3[🆔 Azure AD/Entra ID]
    
    C --> F[🔍 モデル検出]
    F --> F1[📋 静的モデルリスト]
    F --> F2[🌐 検出エンドポイント]
    
    style A fill:#e1f5fe,color:#000,stroke:#0288d1,stroke-width:3px
    style C fill:#f3e5f5,color:#000,stroke:#9c27b0,stroke-width:2px
    style D fill:#e8f5e8,color:#000,stroke:#4caf50,stroke-width:2px
    style E fill:#fff9c4,color:#000,stroke:#ffeb3b,stroke-width:2px
    style F fill:#e3f2fd,color:#000,stroke:#2196f3,stroke-width:2px
    style D1 fill:#f1f8e9,color:#000,stroke:#8bc34a,stroke-width:1px
    style D2 fill:#f1f8e9,color:#000,stroke:#8bc34a,stroke-width:1px
    style D3 fill:#f1f8e9,color:#000,stroke:#8bc34a,stroke-width:1px
    style E1 fill:#fffde7,color:#000,stroke:#ffc107,stroke-width:1px
    style E2 fill:#fffde7,color:#000,stroke:#ffc107,stroke-width:1px
    style E3 fill:#fffde7,color:#000,stroke:#ffc107,stroke-width:1px
    style F1 fill:#e8f4fd,color:#000,stroke:#03a9f4,stroke-width:1px
    style F2 fill:#e8f4fd,color:#000,stroke:#03a9f4,stroke-width:1px
```

**🔧 構成コンポーネントの内訳:**

| コンポーネント | 説明 | 例 |
|--------------|------|----|
| **🌐 ゲートウェイエンドポイント** | ベース URL、API バージョン、カスタムヘッダー | `https://my-gateway.company.com/api/v1`, `X-Custom-Header: value` |
| **🔑 認証** | セキュリティ資格情報と方法 | API キー、OAuth トークン、Azure AD 統合 |
| **🔍 モデル検出** | 利用可能なモデルを見つける方法 | 静的リストまたは動的検出エンドポイント |

#### 2️⃣ ランタイム通信フロー (エージェント実行中)

```mermaid
%%{init: {'theme':'base', 'themeVariables': {'fontSize': '16px'}}}%%
graph TB
    subgraph ModelDiscovery["📋 モデル検出"]
        direction LR
        A1[🤖 Foundry<br/>Agents Service] -->|1. 構成の読み取り| B1[🔧 接続<br/>構成]
        A1 -->|2. モデルソースの確認| C1{🔍 静的モデルが<br/>構成済?}
        C1 -->|✅ はい| D1[📋 静的<br/>モデルリストの使用]
        C1 -->|🌐 いいえ - 検出 URL| E1[🏢 顧客の<br/>ゲートウェイ]
        E1 -->|3. GET /models| F1[🧠 AI モデル<br/>コレクション]
    end
    
    subgraph InferenceFlow["💬 推論フロー"]
        direction LR
        A2[🤖 Foundry<br/>Agents Service] -->|1. 構成の読み取り| B2[🔧 接続<br/>構成]
        A2 -->|2. POST /chat/completions<br/>ツール付き| C2[🏢 顧客の<br/>ゲートウェイ]
        C2 -->|3. リクエスト転送<br/>モデルへ| D2[🧠 AI モデル<br/>レスポンス]
    end
    
    ModelDiscovery ~~~ InferenceFlow
    
    style A1 fill:#0078d4,color:#fff,stroke:#005a9e,stroke-width:3px
    style B1 fill:#fff3e0,color:#000,stroke:#ff9800,stroke-width:2px
    style C1 fill:#ffd54f,color:#000,stroke:#ff8f00,stroke-width:2px
    style D1 fill:#f0f0f0,color:#000,stroke:#666666,stroke-width:2px
    style E1 fill:#e3f2fd,color:#000,stroke:#2196f3,stroke-width:2px
    style F1 fill:#f0f0f0,color:#000,stroke:#666666,stroke-width:2px
    style A2 fill:#0078d4,color:#fff,stroke:#005a9e,stroke-width:3px
    style B2 fill:#fff3e0,color:#000,stroke:#ff9800,stroke-width:2px
    style C2 fill:#e3f2fd,color:#000,stroke:#2196f3,stroke-width:2px
    style D2 fill:#f0f0f0,color:#000,stroke:#666666,stroke-width:2px
    
    style ModelDiscovery fill:#f0f8ff,stroke:#0078d4,stroke-width:2px
    style InferenceFlow fill:#f9f9f9,stroke:#666666,stroke-width:2px
```

**🔄 接続構成による2つの通信フロー:**

| フロータイプ | ステップ | 目的 | API 呼び出し |
|-------------|---------|------|-------------|
| **📋 モデル検出** | 1. 構成読み取り → 2. ソース確認 → 3. 静的使用 または 検出呼び出し | 利用可能なモデルの取得 | `GET /models` (検出エンドポイントが構成されている場合) |
| **💬 推論フロー** | 1. 構成読み取り → 2. チャットリクエスト作成 | AI モデルリクエスト | `POST /chat/completions` (ツール付き) |

**📝 フローの詳細:**

**モデル検出:**
- ステップ 1: Foundry Agents Service が接続構成を読み取ります
- ステップ 2: Foundry Agents Service は、静的モデルが構成されているか、検出エンドポイントが設定されているかを確認します
- **静的モデルの場合**: 事前に構成されたモデルリストを直接使用します
- **検出エンドポイントの場合**: 顧客ゲートウェイを通じて AI モデルへ `GET /models` を呼び出します

**推論フロー:**
- ステップ 1: Foundry Agents Service が接続構成を読み取ります
- ステップ 2: Foundry Agents Service はツールを使用してチャット完了リクエストを作成します
- ステップ 3: 顧客ゲートウェイはリクエストを AI モデルに転送し、レスポンスを返します

### 🚪 サポートされているゲートウェイタイプ

**🏢 Azure API Management**  
組み込みの Azure 統合と高度なセキュリティ機能を備えたエンタープライズグレードの API ゲートウェイ  
📖 [Azure API Management GenAI ゲートウェイ機能の詳細](https://learn.microsoft.com/ja-jp/azure/api-management/genai-gateway-capabilities)

**🔧 セルフホストゲートウェイ**  
完全な制御が可能な独自のインフラストラクチャにデプロイされたカスタムゲートウェイソリューション

**🌐 サードパーティゲートウェイ**  
MuleSoft、Kong、その他の API 管理プラットフォームなどのエンタープライズソリューション

### ✅ ゲートウェイの前提条件

Azure AI Foundry Agents Service を使用するには、ゲートウェイが以下の要件を満たす必要があります。

**1️⃣ LLM 推論**  
標準的な AI モデルリクエストをサポートするチャット完了エンドポイントを公開すること

**2️⃣ モデル検出**  
以下のオプションのいずれかを選択してください:
- **📋 静的構成**: 接続メタデータにデプロイリストを構成する、または
- **🔍 動的検出**: ゲートウェイ上で get deployment エンドポイントを公開する

**3️⃣ 認証**  
Azure AI Foundry 接続でサポートされている利用可能な認証方法のいずれかを使用すること

**4️⃣ ネットワーク**  
- **🌐 パブリックネットワーク**: ゲートウェイエンドポイントがパブリックインターネット上でアクセス可能な場合、個別のセットアップは不要です
- **🔐 完全に保護されたネットワークのセットアップ**: Agents BYO VNet 機能を使用します
  - **APIM の場合**: [安全な APIM セットアップのための Bicep テンプレート](https://github.com/azure-ai-foundry/foundry-samples/tree/main/infrastructure/infrastructure-setup-bicep/16-private-network-standard-agent-apim-setup-preview) を使用してください。独自のセットアップを使用している場合は、APIM が BYO vnet 内のエージェントサブネットからアクセス可能であることを確認するだけです。
  - **ModelGateway の場合**: ゲートウェイエンドポイントが BYO vnet 内のエージェントサブネットからアクセス可能であることを確認してください。

---

## 🔌 接続カテゴリ

Azure AI Foundry は、ゲートウェイ統合のために主に2つの接続タイプをサポートしています。

### 🏢 APIM (API Management) 接続

Azure API Management 統合シナリオ向けに設計された特殊な接続です。

**🎯 主な特徴:**
- 適切な APIM 固有の処理のために `"category": "ApiManagement"` を使用します
- 標準的な APIM エンドポイントにインテリジェントなデフォルトを提供します
- Azure API Management の命名規則とルーティング規則に従います
- 本番 APIM ゲートウェイシナリオ向けのエンタープライズ対応の完全に保護されたネットワークセットアップ

**🔐 認証サポート:**
- **🔑 API キー**: サブスクリプションキー認証
- **🆔 Microsoft Entra ID**: プロジェクトマネージド ID

📋 **詳細構成**: [APIM 接続オブジェクト](./apim/APIM-Connection-Objects.md)

### 🌉 ModelGateway 接続

セルフホストまたはサードパーティのゲートウェイを通じたさまざまな AI モデルプロバイダー向けの統合接続です。

**🎯 主な特徴:**
- 適切なルーティングのために `"category": "ModelGateway"` を使用します
- 複数の AI プロバイダー (Azure OpenAI, OpenAI など) 向けの単一インターフェース
- 静的モデル構成と動的モデル検出の両方をサポートします
- API キーと OAuth クライアント資格情報認証をサポートします

📋 **詳細構成**: [ModelGateway 接続オブジェクト](./model-gateway/ModelGateway-Connection-Objects.md)

---

## ⚠️ 現在の制限事項

### 🚧 プレビューの制限事項

| 側面 | 現在のステータス |
|-----|----------------|
| **🔄 プレビューステータス** | 機能はプレビュー段階であり、破壊的な変更が行われる可能性があります |
| **🖥️ UI サポート** | UI サポートは現在利用できません - 接続管理には Azure CLI が必要です |
| **🤖 エージェントサポート** | プロンプトエージェントをサポートします |
| **🏢 APIM ティアサポート** | Azure API Management Standard v2 および Premium ティアのみサポートされています |

---

## 📋 前提条件

### 🔧 Azure 要件

| 要件 | 説明 |
|-----|-----|
| **☁️ Azure サブスクリプション** | Foundry へのアクセス権を持つアクティブなサブスクリプション |
| **📊 Foundry プロジェクト** | Foundry ワークスペース内に構成されたプロジェクト |

### 🛠️ ツールと SDK

| ツール | 説明 | リンク |
|-------|-----|------|
| **Azure CLI** | 最新バージョンがインストールされ、構成されていること | *公式 Azure ドキュメントからインストール手順を入手可能* |
| **Foundry SDK** | 開発用 Agents V2 SDK | [Azure AI Projects Agent Samples](https://github.com/Azure/azure-sdk-for-python/tree/main/sdk/ai/azure-ai-projects/samples/agents) \| [Agent Basic Sample](https://github.com/Azure/azure-sdk-for-python/blob/main/sdk/ai/azure-ai-projects/samples/agents/sample_agent_basic_async.py) |
| **接続セットアップ** | 接続用 Bicep テンプレート | [APIM テンプレート](./apim) \| [Model Gateway テンプレート](./model-gateway) |

### 🚪 ゲートウェイの前提条件

#### 🏢 Azure API Management の場合

📚 **完全なセットアップガイド**: [Azure API Management Setup for Foundry Agents](./apim/apim-setup-guide-for-agents.md)  

- **🏗️ APIM インスタンス**: Azure API Management Standard v2 または Premium ティア
- **🔑 サブスクリプションキー**: API アクセス用の有効なサブスクリプションキー  
- **📦 モデルデプロイ**: APIM を通じてデプロイされアクセス可能な AI モデル
- **🌐 ネットワークアクセス**: Foundry からアクセス可能な APIM インスタンス

#### 🔧 セルフホスト/サードパーティゲートウェイの場合

- **🌐 ゲートウェイエンドポイント**: パブリックにアクセス可能、またはネットワークアクセス可能なゲートウェイ URL
- **🔐 API 資格情報**: 有効な API キーまたは OAuth 資格情報
- **💬 モデルエンドポイント**: ゲートウェイを通じて公開されるチャット完了エンドポイント
- **🔍 検出エンドポイント**: *(オプション)* 動的構成用のモデル検出エンドポイント

---

## 🚀 クイックスタート

### ステップ 1️⃣: 環境の準備

1. **📥 サンプルリポジトリのクローン**:
   ```bash
   git clone https://github.com/azure-ai-foundry/foundry-samples.git
   cd foundry-samples/infrastructure/infrastructure-setup-bicep/01-connections
   ```

2. **🎯 接続タイプの特定**:
   - Azure API Management ゲートウェイには APIM テンプレートを使用します
   - その他のゲートウェイタイプには ModelGateway テンプレートを使用します

### ステップ 2️⃣: ゲートウェイ接続の作成

📚 **詳細手順**:
- **APIM 接続**: [APIM セットアップガイド](./apim/apim-setup-guide-for-agents.md) - Azure API Management の完全なウォークスルー
- **ModelGateway 接続**: [ModelGateway セットアップガイド](./model-gateway/modelgateway-setup-guide-for-agents.md) - セルフホスト/サードパーティゲートウェイ向けのステップバイステップガイド

1. **📋 適切なテンプレートの選択**:
   ```bash
   # Azure API Management の場合
   ls apim/connection-apim-*.bicep
   
   # その他のゲートウェイの場合
   ls model-gateway/connection-modelgateway-*.bicep
   ```

2. **⚙️ 接続パラメータの構成**:
   ```bash
   # パラメータファイルをコピーして編集
   cp model-gateway/parameters-basic.json my-gateway-params.json
   ```

3. **🚀 接続のデプロイ**:
   ```bash
   az deployment group create \
     --resource-group <your-resource-group> \
     --template-file model-gateway/connection-modelgateway-basic.bicep \
     --parameters @my-gateway-params.json
   ```

### ステップ 3️⃣: エージェントのデプロイとテスト

📚 **エージェント開発ガイド**: [Azure AI Projects Agent Samples](https://github.com/Azure/azure-sdk-for-python/tree/main/sdk/ai/azure-ai-projects/samples/agents) - 完全なサンプルとチュートリアル

1. **🔧 モデルデプロイ名の構成**:
   ```bash
   export AZURE_AI_MODEL_DEPLOYMENT_NAME="<connection-name>/<model-name>"
   # 例: AZURE_AI_MODEL_DEPLOYMENT_NAME="my-gateway-connection/gpt-4o"
   ```

2. **🤖 エージェントの作成と実行**:

   [Azure AI Projects Agent Samples](https://github.com/Azure/azure-sdk-for-python/tree/main/sdk/ai/azure-ai-projects/samples/agents) リポジトリのサンプルエージェントの1つを使用して、ゲートウェイ接続をテストします。

3. **✅ セットアップの検証**:
   - Foundry ポータルで接続ステータスを確認する
   - エージェントの応答をテストする
   - リクエストがゲートウェイを通じてルーティングされていることを確認する

---

## 📚 リソースとリンク

### 🏢 APIM 接続

| リソース | 説明 | リンク |
|----------|-----|------|
| **🏢 Azure API Management セットアップガイド** | AI Foundry と Azure OpenAI リソースのインポート、リスト/取得デプロイエンドポイントの追加、および検証のための完全なガイド | [APIM セットアップガイド](./apim/apim-setup-guide-for-agents.md) |
| **🔗 APIM 接続構成** | APIM 接続の詳細な JSON スキーマ、例、および構成オプション | [APIM 接続オブジェクト](./apim/APIM-Connection-Objects.md) |
| **📋 APIM 接続の作成方法** | Azure API Management ゲートウェイ接続を作成するためのステップバイステップ手順 | [APIM 接続セットアップ README](./apim/README.md) |
| **🔒 プライベートネットワーク APIM セットアップ** | Agents BYO VNet を使用した安全なプライベートネットワーク APIM ゲートウェイセットアップ用の Bicep テンプレート | [プライベート APIM セットアップ](https://github.com/azure-ai-foundry/foundry-samples/tree/main/infrastructure/infrastructure-setup-bicep/16-private-network-standard-agent-apim-setup-preview) |
| **📖 Azure API Management GenAI ゲートウェイ** | Azure API Management GenAI ゲートウェイ機能に関する公式 Microsoft ドキュメント | [GenAI ゲートウェイ機能](https://learn.microsoft.com/ja-jp/azure/api-management/genai-gateway-capabilities) |
| **🔗 APIM での Azure AI Foundry API** | Azure AI Foundry API と Azure API Management の統合に関する公式 Microsoft ドキュメント | [Azure AI Foundry API](https://learn.microsoft.com/en-in/azure/api-management/azure-ai-foundry-api) |
| **🔗 仕様からの Azure OpenAI API** | 仕様から Azure API Management への Azure OpenAI API のインポートに関する公式 Microsoft ドキュメント | [Azure OpenAI API インポート](https://learn.microsoft.com/en-in/azure/api-management/azure-openai-api-from-specification) |

### 🌉 ModelGateway 接続

| リソース | 説明 | リンク |
|----------|-----|------|
| **🌉 ModelGateway セットアップガイド** | Foundry Agents 統合のためのセルフホストおよびサードパーティゲートウェイ構成の完全なガイド | [ModelGateway セットアップガイド](./model-gateway/modelgateway-setup-guide-for-agents.md) |
| **🔗 ModelGateway 接続構成** | ModelGateway 接続の詳細な JSON スキーマ、例、および構成オプション | [ModelGateway 接続オブジェクト](./model-gateway/ModelGateway-Connection-Objects.md) |
| **📋 ModelGateway 接続の作成方法** | セルフホスト/サードパーティゲートウェイ用の ModelGateway 接続を作成するためのステップバイステップ手順 | [ModelGateway セットアップ README](./model-gateway/README.md) |
