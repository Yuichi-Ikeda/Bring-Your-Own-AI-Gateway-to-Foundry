# APIM 接続の例

このフォルダには、Azure AI Foundry プロジェクトへの APIM (API Management) 接続を作成するための Azure Bicep テンプレートが含まれています。

> **⚠️ 重要**: デプロイを実行する前に、[セットアップガイド](./apim-setup-guide-for-agents.md) に従って APIM サービスを適切に構成し、すべての必要なパラメータを取得してください。問題が発生した場合は、[トラブルシューティングガイド](./troubleshooting-guide.md) を参照してください。Agent API 実行時の 404/400/ResourceNotFound/DeploymentNotFound エラーを回避するために、以下のパラメータを必ず収集してください:
> 1. **inferenceApiVersion** - api-version が必要な場合の、チャット完了呼び出し用の API バージョン。
> 2. **deploymentApiVersion** - 動的検出を使用し api-version が必要な場合の、デプロイ操作（デプロイのリストおよび取得操作）用の API バージョン。
> 3. **apiName** - APIM 内の API の名前（例: "foundry", "openai"）
> 4. **deploymentInPath** - チャット完了 API 呼び出し時に、デプロイ ID が URL パスに含まれるか、ボディの model フィールドに含まれるか。
>
> これらのパラメータは、デプロイの成功を確保するために、実際の APIM 構成と一致している必要があります。

## 📚 ドキュメント

- **[セットアップガイド](./apim-setup-guide-for-agents.md)** - APIM 接続の完全な構成ガイド
- **[トラブルシューティングガイド](./troubleshooting-guide.md)** - 一般的な問題と検証スクリプトの使用方法を含む解決策

## 前提条件

1. **Azure CLI** がインストールされ、構成されていること
2. API が構成された**既存の APIM サービス**があること
3. **AI Foundry アカウントとプロジェクト**が既に作成されていること

## デプロイ方法

### 静的モデル APIM 接続
```bash
# 1. samples/parameters-static-models.json をリソース ID で編集します
# 2. デプロイ（API キーは APIM サービスから自動的に取得されます）
az deployment group create \
  --resource-group <your-resource-group> \
  --template-file connection-apim.bicep \
  --parameters @samples/parameters-static-models.json
```

### 動的検出 APIM 接続
```bash
# 1. apim-setup-guide-for-agents.md に従って APIM でリストおよび取得エンドポイントの両方を構成します
# 2. samples/parameters-dynamic-discovery.json をリソース ID で編集します
# 3. デプロイ（API キーは APIM サービスから自動的に取得されます）
az deployment group create \
  --resource-group <your-resource-group> \
  --template-file connection-apim.bicep \
  --parameters @samples/parameters-dynamic-discovery.json
```

### カスタムヘッダー APIM 接続
```bash
# 1. samples/parameters-custom-headers.json をリソース ID で編集します
# 2. デプロイ（API キーは APIM サービスから自動的に取得されます）
az deployment group create \
  --resource-group <your-resource-group> \
  --template-file connection-apim.bicep \
  --parameters @samples/parameters-custom-headers.json
```

### カスタム認証 APIM 接続
```bash
# 1. samples/parameters-custom-auth-config.json をリソース ID で編集します
# 2. デプロイ（API キーは APIM サービスから自動的に取得されます）
az deployment group create \
  --resource-group <your-resource-group> \
  --template-file connection-apim.bicep \
  --parameters @samples/parameters-custom-auth-config.json
```

## 検証機能

テンプレートには組み込みの検証機能が含まれています:
- **無効な構成**: 「ERROR: Cannot configure both static models and dynamic discovery.」で失敗します
- **構成不足**: 「ERROR: Must configure either static models (staticModels array) OR dynamic discovery (listModelsEndpoint, getModelEndpoint, deploymentProvider). Cannot have neither.」で失敗します

## パラメータファイル

- `samples/parameters-static-models.json`: 事前に定義された静的モデルリストを使用した APIM 接続用
- `samples/parameters-dynamic-discovery.json`: 動的モデル検出を使用した APIM 接続用（エンドポイント構成を含む）
- `samples/parameters-custom-headers.json`: カスタムリクエストヘッダーを使用した APIM 接続用
- `samples/parameters-custom-auth-config.json`: カスタム認証構成を使用した APIM 接続用

これらのファイルを編集して、環境に合わせたリソース ID と構成を更新してください。
