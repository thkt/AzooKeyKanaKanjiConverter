# Zenz の推論バックエンド

この専用ブランチは Apple 向けのバイナリを取得しません。Zenzai または ZenzaiCPU を有効にし、ホストが同一リビジョンの CZenzBackend を使って初回の変換前に azk_register_neural_backend_v1 を呼びます。登録する表は不変でプロセス終了まで有効とし、revision と state 系以外の関数をすべて指定します。登録はスレッドセーフで、同じポインタを再登録できます。別の表や不完全な表は false を返します。未登録の CLI などでは辞書変換のみ利用できます。以下は上流版の手順です。

単体確認は clang -std=c11 -DAZK_EXTERNAL_BACKEND -I Sources/CZenzBackend/include Sources/CZenzBackend/backend.c Tests/ExternalBackend/main.c -o .build/backend-test && .build/backend-test で実行します。

> `ZenzBackend.xcframework` は AZKKC 専用のプライベートフレームワークです。単体利用や外部からの直接リンクはサポート対象外です。
> リリース間の C API・ABI 互換性は保証しません。AZKKC が指定する対応バイナリを使用してください。

AZKKC の Swift コードは、バージョン付き C ABI の関数テーブルを通じてモデルと推論コンテキストを操作します。macOS・iOS・tvOS・visionOS で `Zenzai` または `ZenzaiCPU` を有効にすると、SwiftPM が `Package.swift` に固定された配布版を取得します。

`ZenzBackend.xcframework` には同じ C アダプターと llama.cpp b4846 を組み込みます。配布対象は macOS（arm64、x86_64）、iOS・tvOS・visionOS の実機（arm64）と Simulator（arm64、x86_64）です。スライス間で共通なのは C ABI です。各スライスのネイティブ実装は、プラットフォームごとに更新できます。iOS の `ZenzaiCPU` では CPU のみを推論に使います。

llama.cpp は iOS 実機での少数トークンの処理速度と macOS Metal の安定性を踏まえて b4846 に固定しています。バージョン更新時は、iOS 実機の入力遅延、CPU の重み再配置によるメモリ使用量、Metal の終了時処理を再確認します。

## ローカルでの確認

Xcode と CMake を用意し、AZKKC のルートで実行します。

```bash
Native/ZenzBackend/build-xcframework.sh Native/ZenzBackend/Artifacts
AZK_LOCAL_ZENZ_FRAMEWORK=1 swift build -c release --traits Zenzai
```

Xcode で利用側をビルドする場合も、ローカルの AZKKC を指定して `AZK_LOCAL_ZENZ_FRAMEWORK=1` を付けます。SwiftPM が対象プラットフォームのスライスを選び、Xcode がアプリに同梱して署名します。

配布版の更新方法は [ZenzBackend の配布](ZenzBackendRelease.md) を参照してください。

Linux・Windows では既存のシステムライブラリを C ABI 経由で使用します。
