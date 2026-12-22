[![RuboCop](https://github.com/naniwanoshikin/pk-map/actions/workflows/rubocop.yml/badge.svg)](https://github.com/naniwanoshikin/pk-map/actions/workflows/rubocop.yml)

# PKmap
```
外で運動できる所を探しませんか。
人気のスポットを紹介するサービスです。
```
### [公開ページ](https://pkmap.onrender.com)
無料プランのため初回起動にやや時間がかかります。
ゲストログインボタンがあります。

## 実装機能

### ユーザー関連
* ユーザー登録・編集 (Devise)
* ユーザー検索・デバウンス (Turbo Frames)
* フォロー / フォロワー

### スポット関連
* **投稿一覧ページ**
  * ストリートビュー & 遅延読み込み

|タイムライン|ユーザー画面|
| :---: | :---: |
|![タイムライン](https://user-images.githubusercontent.com/67915047/158372178-f114d3a2-51a9-4719-8618-ad869ae6a670.jpg)|![ユーザー画面](https://github.com/user-attachments/assets/87ebd7d6-b7e1-4853-a8f3-fa710a25b67c)|
| **オートコンプリート** (Places API New)・検索クリア | - |
| 地図・ピン・吹き出しの表示 | - |
| **投稿とピンの削除** (Turbo Streams) | 投稿の削除 (Turbo Streams) |
| **ページ切替ボタン** (Turbo Frames) | **もっと見るボタン** (Turbo Streams) |
| - | **タブの高速切替** (Turbo Frames) |
| 現在地へジャンプ | - |
| **単一インデックス** | **複合インデックス** |


* **投稿詳細ページ**

|投稿詳細|モーダル画面|
| :---: | :---: |
|![投稿詳細](https://user-images.githubusercontent.com/67915047/159012821-92dee965-7d5c-4892-b2d0-cbc16d7b5c10.jpg)|![レビュー](https://github.com/user-attachments/assets/2247d83f-d83c-4cb7-9d07-1b3c3c7ab23c)|
| **住所名のメモ化** (Solid Cache)| - |
| **レビュー一覧・削除** (Turbo Streams)| **レビューする** (Turbo Streams) |
| HTTPキャッシュ| - |
| ワンクリックコピー| - |

### その他 フロント側
* ドロワー (Bootstrap)
* フォームの二重送信防止 / プログレスバー最適化
* フラッシュの自動消去 (Stimulus)
### その他 サーバー側
* **クエリ最適化・N+1対策** (Bullet)
* **複合・単一インデックス最適化**
* ページネーション (kaminari)
* **通知関連**: フォロー・レビュー・高評価

---

## 今後の課題
* 地図上の「このエリアで再検索」ボタン
* **スポット評価による絞り込み検索の実装**: チェックボックス（ジャンプ・ラシェ・レール・鉄棒など）によるリアルタイム抽出 (AND検索) と、`spot_type` カラムへのGINインデックス最適化

### バージョン移行履歴
| 環境 | 初期 | 現在 | 今後 |
| :--- | :--- | :--- | :--- |
| **Rails** | 6.0.4 | **8.1.4.1** | - |
| **Ruby** | 2.7.6 | **3.4.13** | - |
| **Bootstrap** | 3.4.1, 4.6.1 | **5.3.8** | - |
| **JS** | jQuery 3.6.0| **バニラJS Stimulus** | -  |
| **ビルド** | Webpacker | **webpack** | -  |
| **テンプレート** | slim | **ERB** | -  |
| **本番環境** | heroku | Render + Neon | AWS (ECS)  |
<!-- | **Rspec** | 3.10 | 8.1.0 | - | -->

---
## 使用技術
### フロントエンド
* **マークアップ / スタイリング**: HTML, ERB / Sass / Bootstrap 5.3.8
* **言語**: JavaScript
* **フレームワーク**: Hotwire (Turbo / Stimulus)
* **ビルドツール**: webpack

### バックエンド
* **言語**: Ruby 3.4.13
* **フレームワーク**: Ruby on Rails 8.1.4.1
* **認証**: Devise 5.0.4
* **キャッシュ**: Solid Cache (PostgreSQL)
* **静的解析**: RuboCop (rubocop-rails)
* **テスト**: RSpec 8.1.0

### 外部API: Google Cloud
* 対象: タイムライン / 投稿詳細ページ
* **コスト・不正利用対策**: リクエスト上限（1日300回まで）を設定
* **ブラウザ側（リファラ制限）**: Maps JavaScript API / Places API (New) / Street View Static API
* **サーバー側（Solid Cache）**: Geocoding API

### データベース & インフラ
* **データベース**: PostgreSQL 17 / Neon (Serverless PostgreSQL)
* **開発環境**: Docker 20.10.17 / docker-compose 2.3.3
* **本番環境**: Render (Docker Web Service / Auto-Deploy)
* **バージョン管理 / CI**: Git / GitHub / GitHub Actions

<details>
<summary><strong>インフラ構成図</strong></summary>

```mermaid
graph LR
  User["ユーザー<br>(ブラウザ)"]

  subgraph GitHub
    Repo["GitHub リポジトリ"]
    Actions["GitHub Actions<br>(RuboCop)"]
  end

  subgraph Render["Render (Docker Web Service)"]
    Rails["Ruby on Rails 8.1<br>(Puma / Hotwire)"]
  end

  subgraph Neon["Neon (Serverless PostgreSQL 17)"]
    DB[("PostgreSQL<br>アプリデータ")]
    Cache[("Solid Cache<br>Geocodingキャッシュ")]
  end

  subgraph GCP["Google Cloud Platform"]
    BrowserAPI["ブラウザ用API (リファラ制限)<br>・Maps JavaScript API<br>・Places API (New)<br>・Street View Static API"]
    ServerAPI["サーバー用API<br>・Geocoding API"]
  end

  User -->|HTTPSリクエスト| Rails
  User -->|地図・検索・画像表示| BrowserAPI
  Rails <-->|SQLクエリ| DB
  Rails <-->|キャッシュ読み書き| Cache
  Rails -->|未キャッシュ時のみ住所変換| ServerAPI
  Repo -->|Push| Actions
  Repo -->|Auto-Deploy| Rails
```
</details>

<details>
<summary><strong>ER図</strong></summary>
カウンターキャッシュ（`posts_count`, `reviews_count`, `following_count`, `followers_count`）によるクエリ削減と、`solid_cache_entries` による外部API（Geocoding API）レスポンスの永続キャッシュを組み込んだ設計です。

```mermaid
erDiagram
  users ||--o{ posts : "投稿する"
  users ||--o{ reviews : "レビューする"
  posts ||--o{ reviews : "レビューされる"
  users ||--o{ goods : "高評価する"
  reviews ||--o{ goods : "高評価される"
  users ||--o{ bads : "低評価する"
  reviews ||--o{ bads : "低評価される"
  users ||--o{ relationships : "フォロー・フォロワー"
  users ||--o{ notifications : "通知を送る・受け取る"
  posts ||--o{ notifications : "通知対象"
  reviews ||--o{ notifications : "通知対象"

  users {
    bigint id PK
    string name
    string email "UK"
    string address
    float latitude
    float longitude
    boolean admin
    integer posts_count "カウンターキャッシュ"
    integer reviews_count "カウンターキャッシュ"
    integer following_count "カウンターキャッシュ"
    integer followers_count "カウンターキャッシュ"
  }

  posts {
    bigint id PK
    bigint user_id FK
    text content
    string address
    float latitude
    float longitude
    string spot_quality
    text_array spot_type "PostgreSQL配列(ラシェ/レール/鉄棒)"
    integer reviews_count "カウンターキャッシュ"
  }

  reviews {
    bigint id PK
    bigint user_id FK
    bigint post_id FK
    string content
    integer score
  }

  goods {
    bigint id PK
    bigint user_id FK
    bigint review_id FK
  }

  bads {
    bigint id PK
    bigint user_id FK
    bigint review_id FK
  }

  relationships {
    bigint id PK
    integer follower_id "UK(複合)"
    integer followed_id "UK(複合)"
  }

  notifications {
    bigint id PK
    integer visitor_id
    integer visited_id
    integer post_id
    integer review_id
    string action
    boolean checked
  }

  solid_cache_entries {
    bigint id PK
    binary key "Geocoding APIリクエストキー"
    binary value "キャッシュ済み市区町村名"
    bigint key_hash "UK"
    integer byte_size
  }
```
</details>

<!-- * その他 -->
  <!-- * Visual Studio Code -->
  <!-- ファビコン -->
  <!-- * Adobe Fresco -->
  <!-- * System spec -->
  <!-- * Request spec -->

<!-- ## パフォーマンス・運用コスト最適化の取り組み
サーバーレスDB（Neon）とのネットワーク往復回数（RTT）および外部APIコストを削減するため、Bullet によるクエリ監視のもと全主要画面のチューニングを実施しました。

<details>
<summary><strong>具体的な改善実績と数値（クリックで詳細を表示）</strong></summary>

* **複合インデックス追加と重複インデックス棚卸し**: `reviews`（`[user_id, created_at]` / `[post_id, created_at]`）および `notifications`（`[visited_id, checked]` / `[visited_id, created_at]`）へ複合インデックスを導入しつつ重複単一インデックス7件を削除。レビュー投稿一覧のメインSQLを **6.6ms ➔ 2.2ms（約3倍速）**、通知一覧のDB処理時間を **15.0ms ➔ 6.2ms（約59%短縮）** に改善。
* **HTTPキャッシュによる投稿詳細の高速化（`stale?` / `touch` 連動）**: `PostsController#show` に条件付きGETを導入し、未更新時のサーバー応答時間を **1237ms ➔ 15ms（約98.8%短縮）**、DBクエリ数を **10クエリ ➔ 4クエリ**、HTML描画・転送量をゼロに削減。
* **フロントエンド通信量・初期表示の最適化（Lazy Load / APIスクリプト限定）**: 画像への `loading="lazy"` と縦横サイズ指定の追加、および Google Maps JS の読み込みを地図使用ページのみに限定し、不要ページの通信回数を **45回 ➔ 36回**、リソース総量を **3.5MB ➔ 1.9MB（約46%削減）**、レイアウトズレ（CLS）を **0** に改善。
* 投稿削除（`posts/destroy`・ホーム画面）: **11クエリ ➔ 10クエリ / 完了時間 565ms ➔ 173ms（約3.3倍速）**
* 投稿削除（`posts/destroy`・ユーザー詳細）: **11クエリ ➔ 6クエリ（約45%削減） / 完了時間 325ms ➔ 94ms（約3.5倍速）**
* **単一カラムインデックスによるソート負荷軽減**: ホームタイムラインの新着順取得（`ORDER BY created_at DESC`）に合わせ `posts.created_at` へ単一カラムインデックスを追加し、投稿一覧取得SQL（`Post Load`）の実行時間を **4.1ms ➔ 1.9ms（約54%短縮）** に改善。データ増加時も全件ソート（フルスキャン）が発生しない設計を実現。
* **HTML通信量の削減（JSONシリアライズ最適化）**: 地図用JSONの出力項目を必須4カラムに限定し、データサイズを **1,743バイト ➔ 509バイト（約71%削減）** に低減。
* **Google Maps API 課金・通信量の削減**: 画面遷移時のマップ読み込み課金を初回1回のみに抑制。
* **サブクエリ化によるSQL高速化**: ホームフィードの多重 `LEFT OUTER JOIN` ＋ `DISTINCT` をサブクエリへ改善し、投稿取得SQLの実行時間を **57.3ms ➔ 1.8ms（約32倍速）** に短縮。
* **DBキャッシュによる外部API課金・通信量削減（Solid Cache）**: 詳細住所取得（Geocoding API）の結果を PostgreSQL（`solid_cache_entries`）に永続キャッシュ化し、再デプロイ後もAPI再通信ゼロ・描画時間を **378.7ms ➔ 219.9ms（約42%短縮）** に改善。
* **一括処理・カウンターキャッシュ活用**: `counter_cache` の導入、kaminari の `.without_count` 活用、さらに `insert_all` / `delete_all` / `delete_by` による一括DB操作でデータ増大時もクエリ数が増えない設計を実現。
  * ユーザー一覧（`users/index`）: **16クエリ ➔ 4クエリ（75%削減）**
  * ユーザー詳細（`users/show`）: **19クエリ ➔ 5クエリ（約74%削減）**
  * フォロー一覧（`following` / `followers`）: **19クエリ ➔ 6クエリ（約68%削減）**
  * レビュー削除（`reviews/destroy`）: **12クエリ ➔ 9クエリ / 完了時間 1850ms ➔ 319ms（約5.8倍速）**
</details> -->
