[![RuboCop](https://github.com/naniwanoshikin/pk-map/actions/workflows/rubocop.yml/badge.svg)](https://github.com/naniwanoshikin/pk-map/actions/workflows/rubocop.yml)

# PKmap
```
外で運動できる所を探しませんか。
人気のスポットを紹介するサービスです。
```

## 公開ページ
[公開ページ](https://pkmap.onrender.com)
※無料プランのため初回起動にやや時間がかかります。

<!-- ## パフォーマンス・運用コスト最適化の取り組み
サーバーレスDB（Neon）とのネットワーク往復回数（RTT）および外部APIコストを削減するため、Bullet によるクエリ監視のもと全主要画面のチューニングを実施しました。

<details>
<summary><strong>具体的な改善実績と数値（クリックで詳細を表示）</strong></summary>

* 投稿削除（`posts/destroy`・ホーム画面）: **11クエリ ➔ 10クエリ / 完了時間 565ms ➔ 173ms（約3.3倍速）**
* 投稿削除（`posts/destroy`・ユーザー詳細）: **11クエリ ➔ 6クエリ（約45%削減） / 完了時間 325ms ➔ 94ms（約3.5倍速）**
* **単一カラムインデックスによるソート負荷軽減**: ホームタイムラインの新着順取得（`ORDER BY created_at DESC`）に合わせ `posts.created_at` へ単一カラムインデックスを追加し、投稿一覧取得SQL（`Post Load`）の実行時間を **4.1ms ➔ 1.9ms（約54%短縮）** に改善。データ増加時も全件ソート（フルスキャン）が発生しない設計を実現。
* **HTML通信量の削減（JSONシリアライズ最適化）**: 地図用JSONの出力項目を必須4カラムに限定し、データサイズを **1,743バイト ➔ 509バイト（約71%削減）** に低減。
* **Google Maps API 課金・通信量の削減**: Turbo Frames ＋ Stimulus によるピン（`AdvancedMarkerElement`）の差分更新。画面遷移時のマップ読み込み課金を初回1回のみに抑制。
* **サブクエリ化によるSQL高速化**: ホームフィードの多重 `LEFT OUTER JOIN` ＋ `DISTINCT` をサブクエリへ改善し、投稿取得SQLの実行時間を **57.3ms ➔ 1.8ms（約32倍速）** に短縮。
* **DBキャッシュによる外部API課金・通信量削減（Solid Cache）**: 詳細住所取得（Geocoding API）の結果を PostgreSQL（`solid_cache_entries`）に永続キャッシュ化し、再デプロイ後もAPI再通信ゼロ・描画時間を **378.7ms ➔ 219.9ms（約42%短縮）** に改善。
* **一括処理・カウンターキャッシュ活用**: `counter_cache` の導入、kaminari の `.without_count` 活用、さらに `insert_all` / `delete_all` / `delete_by` による一括DB操作でデータ増大時もクエリ数が増えない設計を実現。
  * ユーザー一覧（`users/index`）: **16クエリ ➔ 4クエリ（75%削減）**
  * ユーザー詳細（`users/show`）: **19クエリ ➔ 5クエリ（約74%削減）**
  * フォロー一覧（`following` / `followers`）: **19クエリ ➔ 6クエリ（約68%削減）**
  * レビュー削除（`reviews/destroy`）: **12クエリ ➔ 9クエリ / 完了時間 1850ms ➔ 319ms（約5.8倍速）**
</details> -->


## 実装機能

### ユーザー関連
* ユーザー登録・編集 Devise
* ゲストログイン
* フォロー / フォロワー

### スポット関連
* **タイムライン**
  * 地図・ピン・吹き出しの表示
  * 検索 オートコンプリート (Places API New)
  * ストリートビュー
* **投稿一覧ページ**

|タイムライン|ユーザー|
| :---: | :---: |
|![タイムライン](https://user-images.githubusercontent.com/67915047/158372178-f114d3a2-51a9-4719-8618-ad869ae6a670.jpg)|![ユーザー](https://github.com/user-attachments/assets/87ebd7d6-b7e1-4853-a8f3-fa710a25b67c)|
| **投稿・ピンの削除** (Turbo Streams) | **投稿の削除・投稿数の更新** (Turbo Streams) |
| **ページ切替ボタン** (Turbo Frames) | **もっと見るボタン** (Turbo Streams) |


* **投稿詳細ページ**

|投稿詳細|モーダル画面|
| :---: | :---: |
|![投稿詳細](https://user-images.githubusercontent.com/67915047/159012821-92dee965-7d5c-4892-b2d0-cbc16d7b5c10.jpg)|![レビュー](https://github.com/user-attachments/assets/2247d83f-d83c-4cb7-9d07-1b3c3c7ab23c)|
| **住所名のメモ化** (Solid Cache) | **レビューする** (Turbo Streams) |


### その他
* クエリ最適化 N+1対策 （Bullet）
* ドロワー (Bootstrap)
* ページネーション (kaminari)
* フラッシュ (Stimulus)
* **通知関連**: フォロー・レビュー・高評価

---

## 使用技術
### フロントエンド
* **マークアップ / CSS**: HTML, ERB / Sass / Bootstrap 5.3.8
* **言語**: JavaScript
* **フレームワーク**: Stimulus
* **ビルドツール**: webpack

### バックエンド
* **言語**: Ruby 3.4.13
* **フレームワーク**: Ruby on Rails 8.0.5.2
* **認証**: Devise 5.0.4
* **キャッシュ**: Solid Cache (PostgreSQL)
* **静的解析**: RuboCop (rubocop-rails)
* **テスト**: RSpec 6.1.5

### 外部API: Google Cloud
* **ブラウザ側（リファラ制限）**: Maps JavaScript API / Places API (New) / Street View Static API
* **サーバー側（Solid Cache）**: Geocoding API

### データベース & インフラ
* **データベース**: PostgreSQL 17 / Neon (Serverless PostgreSQL)
* **開発環境**: Docker 20.10.17 / docker-compose 2.3.3
* **本番環境**: Render (Docker Web Service / Auto-Deploy)
* **バージョン管理 / CI**: Git / GitHub / GitHub Actions

<!-- * その他 -->
  <!-- * Visual Studio Code -->
  <!-- インフラ構成図 -->
  <!-- * drawio -->
  <!-- ファビコン -->
  <!-- * Adobe Fresco -->
  <!-- * System spec -->
  <!-- * Request spec -->

---

## バージョン移行履歴
| 環境 | 初期 | 現在 | 今後 |
| :--- | :--- | :--- | :--- |
| **Rails** | 6.0.4 | **8.0.5.2** | 8.1 |
| **Ruby** | 2.7.6 | **3.4.13** | - |
| **Bootstrap** | 3.4.1, 4.6.1 | **5.3.8** | - |
| **JS** | jQuery 3.6.0| **バニラJS Stimulus** | -  |
| **ビルド** | Webpacker | **webpack** | -  |
| **テンプレート** | slim | **ERB** | -  |
| **本番環境** | heroku | Render + Neon | AWS (ECS)  |
<!-- | **Rspec** | 3.10 | 6.1.5 | 7.x  | -->

## 今後の課題
* Rails 8.1 へのバージョンアップ、構造化イベントレポートの導入
* **スポット評価による絞り込み検索の実装**: ラジオボタン（砂場・スロープ・鉄棒）によるリアルタイム抽出と、`spot_quality` カラムへのインデックス最適化
* ER図 (カウンターキャッシュやSolid Cacheの仕組み)
