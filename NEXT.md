# NEXT

このファイルを読む、または更新する前に、`~/AGENTS.next.md` を読み、その指示に従うこと。
`~/AGENTS.next.md` が存在しない場合は、このファイルを整理・削除せず、利用者に確認すること。
このルールは、ユーザーから明示的な指示がない限り変更しない。
このファイルは、コピー先で次回再開に必要な最小限の情報へ置き換えて使う。

## 現在の状態

- Qt 6.5 以上を使う QML + C++ のタスク管理アプリ。タスクの追加・編集・削除、完了管理、並べ替え、フィルター、SQLite 永続化、JSON インポート／エクスポートを実装済み。
- 設定ダイアログにインポート、エクスポート、テーマ変更を集約。タスク一覧にはスクロールバーを配置。
- ペットは `PetCharacter.qml` が状態・遷移・タイマーを管理し、`PetSprite.qml` が画像・移動・アニメーションを担当。sleep、drowsy、walk、watch、food、prejump、jump の各状態を実装済み。
- 起床時は sleep → drowsy → prejump → jump → prejump → walk。無操作後の sleep、タスク完了時の food、期限を確認する状態タイマーも実装済み。
- JSONの形式変換は `TaskJsonCodec` と Import/ExportService、ファイルアクセスは `TaskFileAccess` のネイティブ版／WebAssembly版に分離済み。WebAssemblyではブラウザーのファイル選択・ダウンロードAPIを使う。
- 通常版では `QFileDialog` でJSONファイルを選択し、インポート元とエクスポート先・ファイル名を指定できる。保存ダイアログの初期名は `tasks.json`。保存には `QSaveFile` を使い、ダイアログのキャンセルはエラー扱いしない。
- 通常版のファイルダイアログにQt Widgetsが必要なため、`main.cpp` は `QApplication` を使い、CMakeでQt Widgetsをリンクする。
- 利用者はWebAssembly版のインポート／エクスポート動作をブラウザー上で確認済み。
- WebAssembly版のSQLiteデータ永続化を追加中。`TaskDatabasePersistenceWasm` が `AppDataLocation` をIDBFSへマウントし、DBを開く前の復元、変更後の同期、保存状態・エラー表示を担当する。通常版はno-op実装で既存のネイティブファイル保存を維持する。
- 最新コミット: `16fff51`（インポート・エクスポートブラウザ対応＆改修、2026-11-30）。現在はブラウザー内データ永続化のtracked変更が未コミット。
- 2026-12-01にQt 6.8.3 MSVC 2022で通常版を構成・ビルドし成功。IDBFSのEM_JS最小リンク確認はEmscripten 4.0.7で成功したが、WebAssembly用Qtキットはこの環境にない。Qt 6.5のWebAssembly対応版が対象とするEmscripten 3.1.25もないため、Wasmアプリのビルド・ブラウザーでの永続化確認は未完了。

## 次にやること

- Qt WebAssemblyキットと対応するEmscripten環境を用意してビルドし、WebAssembly版を同じオリジンで再読み込み／ブラウザー再起動してもデータが残ることを確認する。
- 追加、編集、完了状態変更、削除、インポート後それぞれの永続化、起動時復元、同期失敗の表示を確認する。特に保存中の再読み込みと複数タブでの同時編集はリスクとして確認する。
- 通常版のファイルダイアログを実行環境でも確認する。Qt 6.8.3 MSVC 2022でのビルドは成功済み。

## 未完了

- IDBFS永続化のWebAssemblyビルド・ブラウザー確認、および通常版のファイルダイアログ実行確認。

## 触るファイル

- `CMakeLists.txt`: IDBFSリンクとプラットフォーム別サービス選択。
- `src/service/TaskDatabasePersistenceWasm.cpp`: IndexedDB復元、IDBFS同期、エラー処理。
- `src/service/TaskDatabasePersistence.h`、`src/service/TaskDatabasePersistenceNative.cpp`: 共通境界と通常版no-op実装。
- `main.cpp`: 永続ストレージ準備完了後にRepository／QMLを初期化。
- `src/viewmodel/TaskViewModel.cpp`、`Main.qml`: DB更新後の同期と保存状態表示。
- `qml/components/StorageStartupError.qml`: 起動時のストレージエラー表示。

## 注意

- `.qtcreator/`、`.vscode/`、`CMakeLists.txt.user`、`deploy.ps1`、`taskanri.code-workspace` は未追跡の利用者ファイル。依頼がない限り変更・削除しない。
- Qt環境がない場合はビルド成功と報告せず、利用可能な環境や代替検証を確認する。
- IndexedDBはブラウザーの同一オリジン内保存であり、端末間同期やブラウザーのサイトデータ消去からの復元はしない。保存中表示が消える前のページ終了では直近の変更が未保存の可能性がある。
- ジャンプは起床時の経路に限る。無操作後の drowsy → sleep は維持する。

## 関連ファイル

- 再開時に確認する主要ファイル:
- `Main.qml`: メイン画面、タスク一覧、設定ダイアログとの接続
- `qml/components/PetCharacter.qml`: ペット状態遷移とタイマー
- `qml/components/PetSprite.qml`: ペット画像、歩行・食事・ジャンプ表示
- `CMakeLists.txt`: C++/QMLターゲット、Qt依存、QML/SVGリソース登録
- `src/service/TaskFileAccess.h`: 共通ファイルアクセス境界
- `src/service/TaskDatabasePersistence.h`: DBファイル永続化境界
- `DECISIONS.md`: 継続するアーキテクチャ判断と仕様
- `backlog.md`: 次回すぐには着手しない残作業・問題・保留事項
