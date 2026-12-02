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
- WebAssembly版のSQLiteデータ永続化を実装済み。`TaskDatabasePersistenceWasm` が `AppDataLocation` をIDBFSへマウントし、DBを開く前の復元と変更後の同期を行う。通常版はno-op実装で既存のネイティブファイル保存を維持する。通常の保存中表示は一覧のレイアウト変動を避けるため表示せず、同期失敗はエラー表示する。
- タスクIDは内部だけに保持し、一覧のヘッダー・行には表示しない。ウィンドウ幅560論理px未満ではカード形式、広い幅では表形式とする。並び順・フィルターは狭い幅で折り返す。
- 設定ダイアログとタスク消化モードは、最大幅を維持しつつ画面幅から左右24pxを引いた幅まで縮む。タスク消化モードの吹き出しと時間設定欄も利用幅に合わせる。
- 最新コミット: `3cc046b`（公開ページ用ファイル、2026-12-02）。直近では `082b717` でモバイル向けダイアログ幅調整、`8af7dba` でフィルター適用タイミングと保存中表示を修正。
- `docs/` に公開ページの `index.html`、WebAssemblyアプリの `apptaskanri.js` / `apptaskanri.wasm`、`qtloader.js`、`qtlogo.svg` を配置済み。GitHub Pagesで以前の公開URL起動は確認済み。2026-12-02にユーザーがビルドしたQt 6.11.1 WebAssembly single-threaded ReleaseからJS/WASMをコピーし、ビルド出力とのSHA-256一致を確認。`qtloader.js` と `qtlogo.svg` はビルド出力と同一だったため変更なし。
- `TaskDatabasePersistenceWasm.cpp` の `EM_JS` 宣言順を修正し、Emscripten 4.0.7でIDBFS呼び出し順を含む最小リンク確認に成功。公開用Wasm成果物は配置済みだが、公開先での起動とIndexedDB永続化のブラウザー確認は未完了。
- PWA対応として `docs/manifest.webmanifest`、`docs/service-worker.js`、kokeko由来の192px・512pxアイコンを追加。ローカルChromiumでService Worker制御、マニフェスト・アイコン参照、Wasmキャッシュ、およびオンライン初回読み込み後のオフライン再読み込みを確認済み。GitHub Pages上でのPWAインストール確認は未完了。公開URLの起動は以前確認済みだが、今回更新したv4キャッシュの反映確認が残っている。
- 2026-12-01、Qt 6.11.1 WebAssembly single-threaded Releaseでアプリをビルドし、`docs/apptaskanri.js` / `docs/apptaskanri.wasm` を更新。`docs/service-worker.js` のキャッシュバージョンをv2へ更新。
- ローカルHTTP配信で320px相当の狭い画面と広い画面を確認。狭い画面ではタスク名、期限、優先度、操作、フィルターが表示され、広い画面では表形式を維持。
- 2026-12-02に公開用JS/WASMを更新し、`docs/service-worker.js` のキャッシュバージョンをv4へ更新。今回の公開更新後に、公開URLでの新ビルド表示・モバイルダイアログ・オフライン起動を再確認する作業は未完了。今回のコピー作業ではビルドやブラウザー確認は行っていない。
- 現在の追跡対象の未コミット変更は、この作業記録（`NEXT.md`、`DECISIONS.md`）。未追跡の利用者ファイルは下記注意欄を参照。
- 2026-12-01にQt 6.8.3 MSVC 2022で通常版を構成・ビルドし成功。通常版のファイルダイアログ実行確認は未完了。

## 次にやること

- 今回の更新がGitHub Pagesへ反映された後、公開URLで320px幅のレイアウト、デスクトップ表形式、Service Workerのv4キャッシュ、PWAのオフライン起動を確認する。
- 同じオリジンで再読み込み／ブラウザー再起動後もデータが残ることを確認する。追加、編集、完了状態変更、削除、インポート後の永続化、起動時復元、同期失敗表示を確認する。
- 保存中の再読み込みと複数タブでの同時編集はリスクとして確認する。
- 通常版のファイルダイアログを実行環境でも確認する。Qt 6.8.3 MSVC 2022でのビルドは成功済み。

## 未完了

- 公開URLで今回のv4キャッシュと新しいWebAssemblyビルドが配信されること、モバイルで設定／タスク消化モードのダイアログが画面内に収まること、PWAオフライン起動を再確認する。
- フィルターを選び直すまで完了状態変更後の一覧表示が維持されることをブラウザーで確認する。以前のブラウザー操作確認ではクリックが画面に反映されず、未検証。
- IDBFS永続化と通常版のファイルダイアログを、それぞれ対象環境で確認する。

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
