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
- 最新コミット: `e513315`（ペットのジャンプ機能追加）。現時点で tracked な未コミット差分はない。
- Qt のビルド／QML検証はこの環境で未確認。以前の CMake 構成では Qt 6.5 の `Qt6Config.cmake` が見つからず、`qmllint` も利用できなかった。

## 次にやること

- Qt 6.5 以上が設定された開発環境でビルドし、最新のQMLを起動してジャンプの開始・画面上端への移動・着地後のwalk復帰を確認する。
- 実行確認で問題が見つかった場合は、状態遷移と座標復帰を優先して修正する。

## 未完了

- 最新コミット後のビルドと実機／画面上での動作確認。

## 触るファイル

- `CMakeLists.txt`: Qt環境でQMLモジュールとSVGリソースを含めてビルドできるか確認。
- `qml/components/PetCharacter.qml`: ジャンプ状態遷移と着地後の復帰を確認。
- `qml/components/PetSprite.qml`: 画像の垂直移動、表示領域外への移動、座標復帰を確認。

## 注意

- `CMakeLists.txt.user`、`taskanri.code-workspace` は未追跡の利用者ファイル。依頼がない限り変更・削除しない。
- Qt環境がない場合はビルド成功と報告せず、利用可能な環境や代替検証を確認する。
- ジャンプは起床時の経路に限る。無操作後の drowsy → sleep は維持する。

## 関連ファイル

- 再開時に確認する主要ファイル:
- `Main.qml`: メイン画面、タスク一覧、設定ダイアログとの接続
- `qml/components/PetCharacter.qml`: ペット状態遷移とタイマー
- `qml/components/PetSprite.qml`: ペット画像、歩行・食事・ジャンプ表示
- `CMakeLists.txt`: C++/QMLターゲットとQML/SVGリソース登録
- `DECISIONS.md`: 継続するアーキテクチャ判断と仕様
- `backlog.md`: 次回すぐには着手しない残作業・問題・保留事項
