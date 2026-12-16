# frozen_string_literal: true

# Geocodingを一時的に無効化 最後に一旦戻す
# Post.skip_callback(:validation, :after, :geocode, raise: false)

# 管理ユーザー
user0 = User.guest0
# ゲスト
user1 = User.guest1
# 一般ユーザー
user2 = User.guest2

# 一般ユーザー n=0..27 -> example-3 ~ 30
last_names  = %w[佐藤 鈴木 高橋 田中 伊藤 渡辺 山本 中村 小林 加藤 吉田 山田 佐々木 山口 松本]
first_names = %w[翔太 蓮 大翔 陽翔 湊 樹 悠真 結衣 陽菜 葵 凛 紬 芽依 美咲 健太]
pk_cities = %w[大阪市 住之江 扇町 鶴見緑地 天王寺 アルカイックホール 明治村 犬山城 名古屋市 岐阜市 神戸市 尼崎市 八尾市 大垣市]

extra_users = 28.times.map do |n|
  email = "example-#{n + 3}@traceur.org"

  User.find_or_create_by!(email: email) do |user|
    user.name     = "#{last_names.sample} #{first_names.sample}"
    user.password = 'parkour'
    user.address  = pk_cities[n % pk_cities.size]
  end
end

user3, user4, user5, user6, user7, user8, user9 = extra_users.first(7)
# 全ユーザー
users = [user0, user1, user2] + extra_users

# -----------------------------------------------
follow_pairs = [
  # active_users が user をフォロー
  *users[1..18].sample(12).product([user0]), # user2~19 から12人
  *users[2..13].sample(9).product([user1]), # user3~14 から9人
  *users[3..12].sample(8).product([user2]), # user4~13 から8人

  # user が passive_users をフォロー
  *[user0].product(users[1..15]), # (2~16) 15人
  *[user1].product(users[2..7]),
  *[user2].product([users[3]] + users[6..7])
]

# ランダムな順番で実行（uniq: ペアの重複を防止）
follow_pairs.uniq.shuffle.each do |active_user, passive_user|
  # フォロー, 通知
  active_user.follow(passive_user)
  active_user.notify_to_follow!(passive_user)
end

# -----------------------------------------------
# 投稿
[
  [user1, %w[鉄棒 グライダー レール], '普通', '真田山公園', '低空グライダー12歩がある', [
    [user0, 4, '行きたくなる', [user6]],
    [user2, 1, 'えぐい', [user0]]
  ]],
  [user3, %w[フリップ 芝生 レール], '普通', '天王寺公園', 'いわゆるてんしばだよ', [
    [user0, 3, 'アクセスしやすいね', []]
  ]],
  [user3, %w[鉄棒 ワークアウト], '普通', '石が辻公園', 'グライダーで木の枝に止まりたい', [
    [user3, 3, '自重トレもよさげ', [user4]]
  ]],
  [user1, %w[ジャンプ 鉄棒], '悪い', '長居公園', 'かなり走れる', [
    [user0, 1, 'スロープ硬いよ..', [user9]],
    [user7, 3, 'まぁまぁな鉄棒', []],
    [user6, 3, 'ランニングしている人で行き交っている', []]
  ]],
  [user3, %w[フリップ 鉄棒], '普通', 'パワーアーツ', 'ピンク色の床', [
    [user2, 3, '去年ようやく2F行ったよ', []]
  ]],
  [user4, %w[ジャンプ 壁], '普通', '浪速公園', '壁が多くて良い', [
    [user1, 2, 'そんなにだった', []],
    [user6, 3, '新しいスポットになる予感', []]
  ]],
  [user2, %w[ジャンプ レール 鉄棒 グライダー], '普通', '上汐町公園', 'グライダーがきつい', [
    [user0, 3, 'キャットきついよな', [user4, user8]]
  ]],
  [user1, %w[ジャンプ フリップ 壁], '普通', '大阪城刻印広場', '坂道を登った先にある', [
    [user0, 4, 'またチクタクしたい', []]
  ]],
  [user1, %w[ジャンプ レール], '普通', '桃谷公園', '斜めのレールがある', [
    [user7, 4, '秋は紅葉映え〜', [user4]]
  ]],
  [user2, %w[ジャンプ 鉄棒], '普通', '杭全神社', '北にも公園がある', [
    [user0, 3, '鉄棒はないぞ', [user4]]
  ]],
  [user2, %w[ジャンプ], '悪い', '服部緑地', 'ふらっと行ってみた', [
    [user7, 3, '遠い', []]
  ]],
  [user2, %w[ジャンプ フリップ 鉄棒 壁], '普通', '久宝寺緑地', '鉄棒が2箇所ある', [
    [user7, 3, '砂場もある', []],
    [user3, 4, '鉄棒が1mくらいの高さでちょうどいい', [user0]],
    [user9, 3, 'わいも', [user3]]
  ]],
  [user2, %w[ジャンプ 壁], '普通', 'クラフトパーク', '高い壁がある', [
    [user0, 4, 'トリックしたい', [user2]]
  ]],
  [user2, %w[ジャンプ フリップ 壁], '普通', '鶴見緑地', '各国の土地がある', [
    [user5, 1, '歩くのがしんどい..', []],
    [user3, 1, '夕方になると中の門が閉まるので要注意..', []]
  ]],
  [user3, %w[フリップ ラシェ 壁], '良い', 'パルクール・アクロバット施設 PK Guild 鶴見店', '安全なマットがあるよ', [
    [user0, 4, '久しぶりにダブルゲイナーしたい!!', [user5]],
    [user3, 5, 'スクートトリプルやるわ', []]
  ]],
  [user6, %w[ジャンプ], '普通', '小牧山城', '城周囲で動ける', [
    [user7, 5, '段差が多い', []],
    [user1, 4, '景色もいい', [user5]]
  ]],
  [user1, %w[ジャンプ], '良い', '明治村', '自然がいい', [
    [user4, 3, 'ここまでくるのに大変だった', [user9]]
  ]],
  [user1, %w[ジャンプ 壁], '良い', '犬山城', '犬山といえば紅葉', [
    [user2, 3, 'いいなぁ愛知行きたくてしょうがない！', [user5]]
  ]],
  [user0, %w[ジャンプ フリップ 壁], '普通', '鶴舞公園', 'ポール使えそう', [
    [user5, 3, '火山ラーメン行きたい', [user3]],
    [user6, 2, '無断駐輪はダメ絶対', []]
  ]],
  [user1, %w[フリップ], '普通', 'cafeくるり', 'cafeなのにトランポリンがある!', [
    [user4, 5, 'オシャレで可愛いcafeだよ', [user6]],
    [user3, 5, 'また行きたい', []]
  ]],
  [user1, %w[フリップ 芝生], '良い', '各務原市民公園', '噴水がある', [
    [user0, 5, 'モンキーで段差超えられないよぉ', []]
  ]],
  [user1, %w[ジャンプ レール], '良い', '岐阜公園', '滝や橋がある', [
    [user4, 4, '柵ができたらしい', []],
    [user3, 3, 'ここは山の麓', [user1, user2]]
  ]],
  [user1, %w[レール], '普通', '矢場町', 'スロープ最高', [
    [user4, 5, 'レールフロー教えて下さい', []]
  ]],
  [user1, %w[ジャンプ レール], '普通', 'エディオン久屋広場', '大きいパイプ', [
    [user8, 1, '歩くのしんどい...', [user3]],
    [user5, 4, '壁が噛みやすい', []],
    [user4, 5, 'レールしたい', [user2, user3, user1]]
  ]],
  [user1, %w[フリップ 芝生], '良い', '学びの森', '良い芝生だった', [
    [user4, 3, 'まぁまぁな壁', []],
    [user3, 4, 'トリッキングバトルできる', [user0, user5, user6, user8]],
    [user7, 4, 'とてもやりやすい^_^', []]
  ]],
  [user1, %w[ジャンプ フリップ ラシェ], '良い', 'MAXATTACK 岐阜', '日本初のPKアパレルショップだってさ', [
    [user5, 5, '1Fがおしゃれ', [user1, user4, user6]],
    [user3, 5, '手作りだって^_^', [user7]],
    [user0, 4, 'いいフローがしたい', [user3, user8]]
  ]],
  [user0, %w[ジャンプ フリップ 芝生], '普通', '久屋大通公園', 'ロサンゼルス広場があったなぁ...', [
    [user5, 4, '枝もないんだね...', [user3]],
    [user3, 4, '橋はあるけどスロープもうないんだな...', [user2, user5]],
    [user7, 5, '改装されて綺麗になったね', [user1, user5, user7, user8]]
  ]]
].each do |post_data|
  author, type, quality, address, content, reviews = post_data # 多重代入 (rubcop 違反なくす為)
  # authorがpostする (場所:, 投稿文:)
  post = author.posts.find_or_create_by!(address:, content:) do |p|
    p.spot_type = type
    p.spot_quality = quality
  end

  reviews.each do |reviewer, score, his_content, good_users|
    # 複数のreviewerがそのpostにreviewする
    review = reviewer.reviews.find_or_create_by!(
      post_id: post.id,     # レビュー先の投稿
      content: his_content, # レビュー文
      score: score          # 点数
    )
    reviewer.notify_to_review!(post, review.id) # 通知

    # good_userがそのreviewを高評価
    good_users.each do |good_user|
      # すでに評価していたら以下をスキップ
      next if good_user.good?(review)

      good_user.good(review)
      good_user.notify_to_good!(review) # 通知
    end
  end
end

# rubocop:disable-next Rails/Output
puts "seed 投入完（User: #{User.count}件, Post: #{Post.count}件, Review: #{Review.count}件）"

# Post(M)
Post.set_callback(:validation, :after, :geocode, if: -> { address.present? && will_save_change_to_address? && errors.blank? })
