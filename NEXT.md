# NEXT

このファイルを読む、または更新する前に、`~/AGENTS.next.md` を読み、その指示に従うこと。
`~/AGENTS.next.md` が存在しない場合は、このファイルを整理・削除せず、利用者に確認すること。
このルールは、ユーザーから明示的な指示がない限り変更しない。
このファイルは、コピー先で次回再開に必要な最小限の情報へ置き換えて使う。

## 現在の状態

- 2026-12-04、利用者より当初予定していた開発作業と一通りの動作確認が完了したとの報告あり。現時点で予定作業はなく、今後の機能追加・修正は新たな依頼に応じて再開する。
- Qt 6.5 以上を使う QML + C++ のタスク管理アプリ。タスクの追加・編集・削除、完了管理、並べ替え、フィルター、SQLite 永続化、JSON インポート／エクスポートを実装済み。
- 設定ダイアログにインポート、エクスポート、テーマ変更を集約。タスク一覧にはスクロールバーを配置。
- ペットは `PetCharacter.qml` が状態・遷移・タイマーを管理し、`PetSprite.qml` が画像・移動・アニメーションを担当。sleep、drowsy、walk、watch、food、prejump、jump の各状態を実装済み。
- 起床時は sleep → drowsy → prejump → jump → prejump → walk。無操作後の sleep、タスク完了時の food、期限を確認する状態タイマーも実装済み。
- JSONの形式変換は `TaskJsonCodec` と Import/ExportService、ファイルアクセスは `TaskFileAccess` のネイティブ版／WebAssembly版に分離済み。WebAssemblyではブラウザーのファイル選択・ダウンロードAPIを使う。
- 通常版では `QFileDialog` でJSONファイルを選択し、インポート元とエクスポート先・ファイル名を指定できる。保存ダイアログの初期名は `tasks.json`。保存には `QSaveFile` を使い、ダイアログのキャンセルはエラー扱いしない。
- 通常版のファイルダイアログにQt Widgetsが必要なため、`main.cpp` は `QApplication` を使い、CMakeでQt Widgetsをリンクする。
- 利用者はWebAssembly版のインポート／エクスポート動作をブラウザー上で確認済み。
- WebAssembly版のSQLiteデータ永続化を実装済み。`TaskDatabasePersistenceWasm` が `AppDataLocation` をIDBFSへマウントし、DBを開く前の復元と変更後の同期を行う。通常版はno-op実装で既存のネイティブファイル保存を維持する。通常の保存中表示は一覧のレイアウト変動を避けるため表示せず、同期失敗はエラー表示する。
- タスクIDは内部だけに保持し、一覧のヘッダー・行には表示しない。ウィンドウ幅560論理px未満ではカード形式、広い幅では表形式とする。並び順・フィルターは狭い幅で折り返す。
- 設定ダイアログとタスク消化モードは、最大幅を維持しつつ画面幅から左右24pxを引いた幅まで縮む。タスク消化モードの吹き出しと時間設定欄も利用幅に合わせる。
- WebAssembly版のタスク名入力では、Qt WASMの日本語IME変換時に既存文字が削れる問題への暫定回避として、変換前の確定文字列・カーソル位置を保存し、確定時に `preeditText` を挿入して復元する。利用者確認で連続変換入力が期待どおり動作。キャンセル時はダイアログ開始時の文字列へ戻す。詳細と制約は `DECISIONS.md` の「WebAssembly版の日本語IME入力」を参照。
- Qt CreatorのWebAssembly Release後ステップ用に `tools/deploy-web.ps1` を作成。ビルドディレクトリのJS/WASMを `docs/` へコピーし、Service Workerのキャッシュ版を1つ上げる。コマンドは `powershell.exe`、引数は `-NoProfile -ExecutionPolicy Bypass -File "<プロジェクトルート>\tools\deploy-web.ps1"`。`e7cb144` および `74a7c78` で公開物更新済み。
- 最新コミット: `74a7c78`（Web版更新、2026-12-04）。直近では `f24836f` でWindows向けZIP更新、`5b1cda5` でアイコン設定、`e7cb144` でWeb版デプロイスクリプトを実行して公開物を更新。
- `3cc046b`（公開ページ用ファイル、2026-12-02）ではJS/WASMとService Workerを更新。直近では `082b717` でモバイル向けダイアログ幅調整、`8af7dba` でフィルター適用タイミングと保存中表示を修正。
- `docs/` に公開ページの `index.html`、WebAssemblyアプリの `apptaskanri.js` / `apptaskanri.wasm`、`qtloader.js`、`qtlogo.svg` を配置済み。GitHub Pagesで以前の公開URL起動は確認済み。2026-12-02にユーザーがビルドしたQt 6.11.1 WebAssembly single-threaded ReleaseからJS/WASMをコピーし、ビルド出力とのSHA-256一致を確認。`qtloader.js` と `qtlogo.svg` はビルド出力と同一だったため変更なし。
- `TaskDatabasePersistenceWasm.cpp` の `EM_JS` 宣言順を修正し、Emscripten 4.0.7でIDBFS呼び出し順を含む最小リンク確認に成功。公開用Wasm成果物は配置済みだが、公開先での起動とIndexedDB永続化のブラウザー確認は未完了。
- PWA対応として `docs/manifest.webmanifest`、`docs/service-worker.js`、kokeko由来の192px・512pxアイコンを追加。ローカルChromiumでService Worker制御、マニフェスト・アイコン参照、Wasmキャッシュ、およびオンライン初回読み込み後のオフライン再読み込みを確認済み。GitHub Pages上でのPWAインストール確認は未完了。デプロイスクリプト実行前のキャッシュ版はv5。
- 2026-12-01、Qt 6.11.1 WebAssembly single-threaded Releaseでアプリをビルドし、`docs/apptaskanri.js` / `docs/apptaskanri.wasm` を更新。`docs/service-worker.js` のキャッシュバージョンをv2へ更新。
- ローカルHTTP配信で320px相当の狭い画面と広い画面を確認。狭い画面ではタスク名、期限、優先度、操作、フィルターが表示され、広い画面では表形式を維持。
- 2026-12-02に公開用JS/WASMを更新し、`docs/service-worker.js` のキャッシュバージョンをv4へ更新。今回の公開更新後に、公開URLでの新ビルド表示・モバイルダイアログ・オフライン起動を再確認する作業は未完了。今回のコピー作業ではビルドやブラウザー確認は行っていない。
- 現在の追跡対象の未コミット変更は `NEXT.md`、`DECISIONS.md` と利用者による `README.md` の変更。`.gitignore` はステージ済みの利用者変更。詳細は作業ツリーで確認すること。
- 2026-12-01にQt 6.8.3 MSVC 2022で通常版を構成・ビルドし成功。通常版のファイルダイアログ実行確認は未完了。

## 次にやること

- 現在の予定作業なし。下記に記録した当初の確認項目を含め、利用者より一通り完了との報告あり。新たな機能追加・修正の依頼があれば作業を再開する。

## 未完了

- 2026-12-04、利用者より当初予定していた項目を含め一通りの動作確認が完了したとの報告あり。

## 触るファイル

- `CMakeLists.txt`: IDBFSリンクとプラットフォーム別サービス選択。
- `src/service/TaskDatabasePersistenceWasm.cpp`: IndexedDB復元、IDBFS同期、エラー処理。
- `src/service/TaskDatabasePersistence.h`、`src/service/TaskDatabasePersistenceNative.cpp`: 共通境界と通常版no-op実装。
- `main.cpp`: 永続ストレージ準備完了後にRepository／QMLを初期化。
- `src/viewmodel/TaskViewModel.cpp`、`Main.qml`: DB更新後の同期と永続化エラー表示。
- `qml/components/StorageStartupError.qml`: 起動時のストレージエラー表示。
- `docs/index.html`、`docs/manifest.webmanifest`、`docs/service-worker.js`、`docs/icons/`: PWAマニフェスト、Service Worker、ホーム画面アイコン。
- `docs/apptaskanri.js`、`docs/apptaskanri.wasm`: WebAssemblyアプリの公開ビルド成果物。

## 注意

- `.gitignore`、`.qtcreator/`、`.vscode/`、`CMakeLists.txt.user`、`deploy.ps1`、`taskanri.code-workspace` は未追跡の利用者ファイル。依頼がない限り変更・削除しない。`build/` はローカルビルド出力であり、公開用成果物の元ファイルとして扱う。
- Qt環境がない場合はビルド成功と報告せず、利用可能な環境や代替検証を確認する。
- IndexedDBはブラウザーの同一オリジン内保存であり、端末間同期やブラウザーのサイトデータ消去からの復元はしない。IDBFS同期完了前にページを閉じると、直近の変更が未保存の可能性がある。
- 公開用WebAssemblyアプリ資産を更新した際は、`docs/service-worker.js` の `CACHE_NAME` を更新する。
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
