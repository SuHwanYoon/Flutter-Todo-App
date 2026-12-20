# みんなのやること (Flutter Todo App)

[![CI](https://github.com/SuHwanYoon/Flutter-Todo-App/actions/workflows/ci.yml/badge.svg)](https://github.com/SuHwanYoon/Flutter-Todo-App/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.35.2-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.9-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-00A8E8)
![Clean Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-2EA44F)

**「みんなのやること」** は、iOS / Android 向けに開発・ストア公開しているクロスプラットフォームのタスク管理アプリです。  
保守性・テスト容易性を重視した **Feature-First Clean Architecture** を軸に、**Cloud Firestore（オンライン同期）と Drift / SQLite（オフライン・ゲスト利用）のデュアル永続化**、**日・韓・英の3言語ローカライズ**、**Fastlane + GitHub Actions によるリリース自動化**まで一貫して設計・実装しています。

[![App Store](https://img.shields.io/badge/App_Store-みんなのやること-0D96F6?style=for-the-badge&logo=apple&logoColor=white)](https://apps.apple.com/jp/app/%E3%81%BF%E3%82%93%E3%81%AA%E3%81%AE%E3%82%84%E3%82%8B%E3%81%93%E3%81%A8/id6755703733)
[![Google Play](https://img.shields.io/badge/Google_Play-みんなのやること-414141?style=for-the-badge&logo=google-play&logoColor=white)](https://play.google.com/store/apps/details?id=com.yoon.flutter_todo_app&hl=ja&gl=JP)

---

## 📱 スクリーンショット

| サインイン / ゲストログイン | マイタスク (ライト) | マイタスク (ダーク) | タスク追加・通知設定 |
| :---: | :---: | :---: | :---: |
| <img src="screenShots/ja_sign_in.png" width="195" alt="サインイン画面"> | <img src="screenShots/ja_all_tasks.png" width="195" alt="マイタスク一覧（ライト）"> | <img src="screenShots/ja_all_tasks_dark.png" width="195" alt="マイタスク一覧（ダーク）"> | <img src="screenShots/ja_add_task.png" width="195" alt="タスク追加画面"> |

| 通知一覧 (過去 / 予定) | ローカル通知 (ロック画面) | ゲストモードアカウント | 設定 (テーマ / 言語切替) |
| :---: | :---: | :---: | :---: |
| <img src="screenShots/ja_notifications.png" width="195" alt="通知画面"> | <img src="screenShots/ja_local_notification.png" width="195" alt="ローカル通知バナー"> | <img src="screenShots/ja_account.png" width="195" alt="ゲストモードアカウント画面"> | <img src="screenShots/ja_settings.png" width="195" alt="設定画面"> |

---

## ✨ 主な機能

- **柔軟な認証 & ゲストモード**
  - メールアドレス/パスワード、Google サインイン、Apple サインインに対応（Firebase Authentication）
  - **登録不要のゲストモード**を搭載し、端末内 SQLite（Drift）のみで即座に利用可能
- **タスク管理・整理機能**
  - タスクの CRUD、優先度（高・中・低）のカラーバッジ表示、完了 / 未完了フィルタリング
  - 6種類のソート（新しい順・古い順・優先度順・完了順・未完了順・通知時刻順）と一括操作（すべて完了 / 未完了 / 削除）
- **ローカル通知 & バッジ同期**
  - 日時指定のリマインダー通知予約（`awesome_notifications`）および編集・個別削除・一括キャンセル
  - 通知一覧画面で「過去」「予定」を分けて表示し、iOS 実通知センターの配信件数に合わせてアプリアイコンバッジを同期
- **3言語ローカライズ（日本語 / 韓国語 / 英語） & テーマ対応**
  - Flutter `gen-l10n` + OS 言語自動検出（未対応言語は英語フォールバック）、設定画面からリアルタイム切替可能
  - iOS（`InfoPlist.strings`）・Android（`strings.xml`）のホーム画面アプリ名も OS 言語に合わせて切り替え
  - ライトモード / ダークモード対応（`SharedPreferences` で永続化）

---

## 🛠️ 技術スタック

| カテゴリ | 使用技術・ライブラリ |
| :--- | :--- |
| **フレームワーク / 言語** | Flutter `3.35.2` / Dart `3.9` |
| **状態管理 / DI** | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` |
| **不変モデル / コード生成** | `freezed`, `json_serializable`, `build_runner` |
| **ルーティング** | `go_router`（認証・ゲスト状態に応じたリダイレクト制御） |
| **クラウドバックエンド** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in` |
| **ローカルDB / 設定保存** | `drift` (`sqlite3_flutter_libs`), `shared_preferences` |
| **通知 / UI 補助** | `awesome_notifications`, `flutter_datetime_picker_plus`, `app_settings`, `google_fonts` |
| **多言語対応** | `flutter_localizations`, `intl` (`l10n.yaml`) |
| **テスト** | `flutter_test`（Unit / Widget / Repository / L10n テスト） |
| **CI / CD** | GitHub Actions, Fastlane (`match`, `pilot`, `deliver`, `supply`) |

---

## 🤔 技術選定の理由

| 技術・ライブラリ | 選定理由（比較・設計上の意図） |
| :--- | :--- |
| **Riverpod (`riverpod_generator`)** | `BuildContext` に依存せず純粋な DI コンテナとして機能するため、Repository・UseCase・Controller 間の依存関係を一貫して管理できます。テスト時の `ProviderScope` によるモック差し替えや、ログイン状態に応じた **Firestore ↔ Drift の実装切り替え**が容易な点を評価して採用しました。 |
| **Freezed** | `Timestamp` など Firestore 固有型への依存をドメイン層から排除し、イミュータブルな値オブジェクト（`Task`, `TaskNotification`, `AuthUser`）を簡潔に定義するために採用しました。`copyWith` と値比較の自動生成により、状態更新のバグとテストコストを抑えています。 |
| **Drift (SQLite)** | `shared_preferences` のようなキーバリュー保存ではなく、日付ソート・完了状態フィルタ・タスク削除時の関連通知一括削除を型安全かつ高速に処理するため選定しました。ストリーム監視（`watch`）にも対応しているため、Firestore 版 Repository と同じリアクティブな UI 更新を実現できています。 |
| **Firebase Auth / Cloud Firestore** | メール・Google・Apple サインインを一つの認証基盤で統合でき、会員ユーザー向けのリアルタイム同期とセキュリティ管理を迅速かつ堅牢に構築できるため採用しました。 |
| **GoRouter** | 認証状態・ゲストモードの切り替えを `refreshListenable` と連動させ、未認証時のルートガードや画面遷移（`/signIn` ⇄ `/main`）を宣言的かつ予測可能に制御するため採用しました。 |
| **awesome_notifications** | 日時指定のローカル通知予約に加え、Android の正確なアラーム権限確認やアプリバッジ管理まで一元的に扱えるため採用しました。さらに `LocalNotificationScheduler` 抽象を挟むことで、実機依存を切り離したユニットテストを可能にしています。 |
| **Flutter `gen-l10n` (ARB)** | サードパーティ製 i18n ライブラリに依存せず公式の型安全なコード生成で翻訳キー漏れを防止しつつ、OS 側で参照されるアプリ名（`InfoPlist.strings` / `strings.xml`）まで一貫して日・韓・英対応するため採用しました。 |
| **Fastlane + GitHub Actions** | 個人開発であっても属人化しない再現可能なリリース体制を構築するため導入しました。iOS の証明書は `match` + 暗号化専用リポジトリで隔離し、テスト実行から各ストアのドラフト提出直前までをワンクリックで安全に実行できます。 |

---

## 🏛️ アーキテクチャ設計（Feature-First Clean Architecture）

機能単位（`authentication`, `task_management`）でディレクトリを分割し、各機能内部を **Presentation / Application / Domain / Data** の 4層に分離しています。  
`Domain` 層に純粋な Dart エンティティとリポジトリ抽象（インターフェース）を置き、`Data` 層が依存関係逆転の原則（DIP）で実装することで、Firebase（Cloud Firestore）とローカル DB（Drift）の切り替えをビジネスロジックや UI に影響を与えずに実現しています。

```mermaid
flowchart LR
    P["Presentation Layer (Screens / Widgets / Controllers)"]
    A["Application Layer (UseCases / Riverpod Providers)"]
    D["Domain Layer (Freezed Entities / Repository Interfaces)"]
    I["Data Layer (Firestore / Drift / DTO Mappers)"]
    C["Core (Router / L10n / Theme / Notifications / Drift DB)"]

    P --> A
    A --> D
    I --> D
    P -.-> C
    A -.-> C
    I -.-> C
```

### ディレクトリ構成

```text
lib/
├── core/
│   ├── l10n/            # ARB 多言語リソース・LocaleProvider・拡張ヘルパー
│   ├── notifications/   # ローカル通知スケジューラ抽象 & AwesomeNotifications 実装
│   ├── router/          # GoRouter 設定・認証/ゲストリダイレクト
│   ├── theme/           # Light/Dark テーマ & 優先度カラー定義
│   ├── utils/           # レスポンシブサイズ計算など共通ユーティリティ
│   └── widgets/         # AsyncValue 共通 UI（エラーダイアログ / ローディング）
└── features/
    ├── authentication/
    │   ├── domain/      # AuthUser, AuthRepository 抽象, 定数
    │   ├── data/        # FirebaseAuthRepository, SessionCleanupHelper
    │   ├── application/ # Auth/Guest セッション Provider
    │   └── presentation/# AuthController, SignIn / Register / Account / Settings 画面
    └── task_management/
        ├── domain/      # Task, TaskNotification エンティティ, Repository 抽象
        ├── data/        # Firestore / Drift 各 Repository, AppDatabase, Mapper
        ├── application/ # TaskUseCases, TaskNotificationUseCases, Providers
        └── presentation/# TaskController, SortController, 各画面・TaskItem
```

---

## 💡 技術的な課題と解決

### 1. アプリ削除後の再インストール時にログイン状態が残る不具合
- **課題**: iOS では Firebase Auth の認証トークンが Keychain に保存され、Android では Auto Backup により認証データが復元されるため、アプリを削除して再インストールしても自動ログイン状態が残ってしまう問題がありました。
- **解決策**:
  - `SharedPreferences` を用いた初回起動検知ヘルパー `SessionCleanupHelper` を実装し、新規インストール判定時に Firebase Auth / Google Sign-In の残存セッションを確実にサインアウト・クリーンアップするようにしました。
  - `AndroidManifest.xml` に `android:allowBackup="false"` および `android:fullBackupContent="false"` を明示し、OS バックアップ経由のセッション復元を防止しました。

### 2. ゲストモード（オフライン）と会員同期（オンライン）の透過的な切り替え
- **課題**: ユーザー登録のハードルを下げてすぐ使える「ゲストモード」を追加しつつ、既存の Firebase ユーザー向けの機能（タスク CRUD・通知予約・削除）とコードやロジックを重複させない設計が求められました。
- **解決策**:
  - `TaskRepository` / `TaskNotificationRepository` をドメイン層で抽象化し、Firebase 用と **Drift (SQLite)** 用の 2 つの実装を用意しました。
  - Riverpod Provider で認証・ゲスト状態に応じて実装を注入するため、`TaskUseCases` や UI は保存先を意識せず同一フローで動作します。

### 3. iOS ローカル通知とアイコンバッジ数の不整合解消
- **課題**: 未来時刻のローカル通知をスケジュールした瞬間にアイコンバッジが増えてしまったり、通知を削除してもバッジ数が実態とズレる事象が発生していました。
- **解決策**:
  - `NotificationHelper` で通知のスケジュール後・キャンセル後・画面表示時に、iOS の `UNUserNotificationCenter` に実際に配信済みの通知件数を取得してバッジ数を再同期する仕組みを導入しました。
  - 通知一覧画面では現在時刻を基準に「過去」「予定」を分離表示し、ログアウト→再ログイン時にも未来の通知をユーザーの現在言語で自動再スケジュールします。

### 4. Fastlane + GitHub Actions によるストア提出直前までの自動化
- **課題**: Firebase 設定ファイル（`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`）や署名鍵（Android Keystore, Apple `.p8` / 証明書）を公開リポジトリに含めずに、両 OS のリリースビルドからストアアップロードまで自動化する必要がありました。
- **解決策**:
  - 機密ファイルは Base64 化して GitHub Secrets で管理し、CI 実行時のみ一時復元したうえでビルド・アップロードを行う構成にしました。
  - **iOS**: `fastlane match`（暗号化専用プライベートリポジトリ + 読み取り専用 Deploy Key）と `app_store_connect_api_key` を組み合わせ、自動ビルド番号インクリメント・`.ipa` 署名・TestFlight 処理待機・App Store バージョン作成およびビルド紐付け（`submit_for_review: false`）まで自動化しました。
  - **Android**: `upload_to_play_store`（`release_status: "draft"`）により、全トラックの最新 `versionCode` を参照して自動採番した署名済み `.aab` を Google Play Console の下書きとして自動登録します。

---

## 🧪 テスト & CI/CD

### 自動テスト構成（計 51 テスト）

```bash
dart analyze --no-fatal-warnings
flutter test --reporter expanded
```

- `test/core/l10n/localization_test.dart` — 言語解決（`en`/`ko`/`ja`・フォールバック）、`SharedPreferences` 永続化、ローカライズ UI 描画検証
- `test/features/task_management/local_repositories_test.dart` — Drift ベースのローカル CRUD・並び替え・完了フィルタ検証
- `test/features/task_management/task_usecases_and_mappers_test.dart` — ユースケース & Firestore Mapper 検証
- `test/features/task_management/task_ui_and_router_test.dart` — UI 状態遷移 & GoRouter リダイレクト検証
- `test/features/authentication/guest_mode_test.dart` — ゲストログイン / ローカルデータ削除検証
- `test/features/authentication/session_cleanup_test.dart` — 再インストール時のセッションクリーンアップ検証
- `test/utils/notification_helper_test.dart` / `test/notifications_screen_test.dart` / `test/all_tasks_screen_notifications_test.dart` — バッジ同期・通知一覧・一括操作検証

### GitHub Actions ワークフロー

| ワークフロー | トリガー | 内容 |
| :--- | :--- | :--- |
| [ci.yml](.github/workflows/ci.yml) | PR / `main` プッシュ | `ubuntu-latest` で `dart analyze` + `flutter test` を自動実行 |
| [ios_release.yml](.github/workflows/ios_release.yml) | 手動実行 (`workflow_dispatch`) | `macos-latest` でテスト後、Fastlane Match + `.ipa` ビルド → TestFlight ＆ App Store ドラフト登録 |
| [android_release.yml](.github/workflows/android_release.yml) | 手動実行 (`workflow_dispatch`) | `ubuntu-latest` でテスト後、署名済み `.aab` ビルド → Google Play ドラフト登録 |

---

## 💻 ローカル環境でのビルド・テストについて

セキュリティ保護のため、Firebase 関連ファイル（`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`）およびリリース署名ファイル（`android/key.properties`, `*.jks`）は `.gitignore` でリポジトリから除外しています。  
ご自身の Firebase プロジェクトを設定のうえ `flutterfire configure` で設定ファイルを生成すると全機能を実行できます。
