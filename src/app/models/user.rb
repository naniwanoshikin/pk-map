# frozen_string_literal: true

class User < ApplicationRecord
  # --- 1. 外部拡張 / マクロ定義 -------------
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  # :confirmable

  # addressが登録されたら, 緯度経度も自動登録
  geocoded_by :address # 緯度経度を算出

  # --- 2. コールバック ---------------
  # 保存時・検索時 に自動で小文字化・前後空白除去 Rails 7.1
  normalizes :email, with: ->(email) { email.strip.downcase }

  # 住所変更時に緯度経度も変更 addressが変更されたときのみ かつバリデーションエラーがない場合のみ
  after_validation :geocode, if: -> { address.present? && will_save_change_to_address? && errors.blank? }

  # --- 3. アソシエーション ---------------
  # 投稿 / レビュー / userがレビューした投稿
  has_many :posts, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :review_posts, -> { distinct }, through: :reviews, source: :post

  # 高/低評価 SQL対策
  has_many :goods, dependent: :delete_all
  has_many :bads, dependent: :delete_all
  # フォローする
  has_many :active_relationships, class_name: 'Relationship', foreign_key: 'follower_id',
                                  dependent: :destroy, inverse_of: :follower
  has_many :following, through: :active_relationships, source: :followed
  # フォローされる
  has_many :passive_relationships, class_name: 'Relationship', foreign_key: 'followed_id',
                                   dependent: :destroy, inverse_of: :followed
  has_many :followers, through: :passive_relationships, source: :follower

  # 自分からの通知 / 相手からの通知
  has_many :active_notifications, class_name: 'Notification', foreign_key: 'visitor_id',
                                  dependent: :delete_all, inverse_of: :visitor
  has_many :passive_notifications, class_name: 'Notification', foreign_key: 'visited_id',
                                   dependent: :delete_all, inverse_of: :visited

  # --- 4. 属性・バリデーション ---------------
  # 10 ユーザ編集用 現在のパスワード
  attr_accessor :current_password

  # 6
  validates :name, presence: true, length: { maximum: 50 }
  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z\d-]+)*\.[a-z]+\z/i
  validates :email, length: { maximum: 255 }, format: { with: VALID_EMAIL_REGEX }
  # 10 入力必須はユーザー登録時のみにする
  validates :password, presence: true, on: :create, allow_nil: true

  # --- 5. クラスメソッド（ゲストログイン）  ---------------
  class << self
    # Sessions(C)
    def guest0
      find_guest(email: 'example-0@traceur.org', name: 'Jason Pole', address: '大阪城公園', admin: true)
    end

    def guest1
      find_guest(email: 'example-1@traceur.org', name: 'ドム🍅', address: '扇町公園')
    end

    def guest2
      find_guest(email: 'example-2@traceur.org', name: 'ティム', address: 'アルカイックホール')
    end

    private

    def find_guest(email:, name:, address:, admin: false)
      find_or_create_by!(email: email) do |user|
        # なければ下記の値になる
        user.name = name
        user.password = 'parkour' # password_confirmationが未入力なら一致をスキップする動きになる
        user.address = address
        user.admin = admin
      end
    end
  end

  # --- 6. インスタンスメソッド ---------------
  # HomePages(C)_@feeds = user.feed
  def feed
    # サブクエリ: 自身がフォローしているユーザー
    target_user_ids = active_relationships.select(:followed_id)
    # メインクエリ: (サブクエリ) + 自身の投稿
    Post.where(user_id: target_user_ids).or(Post.where(user_id: id)).recent
  end

  # selfがother_userをフォロー Relationship(C)
  def follow(other_user)
    active_relationships.create(followed: other_user)
  rescue ActiveRecord::RecordNotUnique
    # 連打などで重複エラーが起きた場合のみ、既存のレコードを返す クエリ+1増
    active_relationships.find_by(followed: other_user)
  end

  # selfがother_userをフォロー解除
  # def unfollow(other_user)
  #   active_relationships.find_by(followed_id: other_user.id)&.destroy
  # end

  # selfがother_userをフォローしてたらtrue テストで使う？
  # def following?(other_user)
  #   following.include?(other_user)
  # end

  # ------------------------------
  # userがreviewを各評価 / Goods,Bads(C) (seeds.rb)
  def good(review)
    goods.create(review: review)
  end

  def bad(review)
    bads.create(review: review)
  end

  # selfがreviewを評価してたらtrue (goods/good) (bads/bad) (db/seeds)
  def good?(review)
    review.goods.any? { |good| good.user_id == id }
  end

  def bad?(review)
    review.bads.any? { |bad| bad.user_id == id }
  end

  # 高評価, 低評価を解除 / Goods(C), Bads(C)
  # def ungood(review)
  #   goods.find_by(review_id: review.id)&.destroy
  # end

  # def unbad(review)
  #   bads.find_by(review_id: review.id)&.destroy
  # end

  # Ransack 検索を許可するカラム
  def self.ransackable_attributes(_auth_object = nil)
    %w[name]
  end

  # --- 7. 通知 ---------------

  # selfがuserにフォローを通知 Relationships(C)
  def notify_to_follow!(user)
    # 過去にuserへのフォロー通知があれば、ここで処理終了 = 「ボタン連打」への備え
    return if active_notifications.exists?(visited_id: user.id, action: 'follow')

    # なければ、userに通知を作成/保存
    active_notifications.create(visited_id: user.id, action: 'follow')
  end

  # selfがそのpostをしたユーザーにreviewを通知 複数回通知可 Reviews(C), seed
  def notify_to_review!(post, review_id)
    # そのpostにレビューしたことのある自分以外のユーザーid
    visitor_ids = post.reviews.where.not(user_id: id).distinct.pluck(:user_id)
    # 通知を送る相手のIDリスト 自分の投稿へは除外
    # そのpostの過去のレビュアー全員へ、誰もレビューしていなければ投稿者へ
    target_ids = (visitor_ids.presence || [post.user_id]) - [id]
    return if target_ids.empty?

    # 投稿者に「あなたの投稿にレビューがつきました」
    # 過去のレビュワー全員に「あなたがレビューした投稿に、新しく別のレビューが追加されました」
    notifications = target_ids.map do |visited_id|
      {
        visitor_id: id,         # 自分
        visited_id: visited_id, # レビュー先の投稿ユーザー
        post_id: post.id,       # レビュー先の投稿
        review_id: review_id,   # レビューid
        action: 'review',
        checked: false          # 未読
      }
    end
    # 通知を保存 集めた配列を1回のSQLでまとめてDBへ登録
    # rubocop:disable-next Rails/SkipsModelValidations
    Notification.insert_all(notifications)
  end

  # selfがreviewユーザーに高評価を通知 Goods(C)
  def notify_to_good!(review)
    # 1. 自身のreviewに対して評価は除外（自分への通知を防ぐ）
    return if id == review.user_id

    # 2. 過去にreviewに対する通知が存在するなら、即終了（ボタン連打対策）
    # review.user_id, # 評価されたレビューのユーザー
    # review.id,      # 評価されたレビューのid
    return if active_notifications.exists?(visited_id: review.user_id, review_id: review.id, action: 'good')

    # 3. 通知を作成/保存
    active_notifications.create(visited_id: review.user_id, review_id: review.id, action: 'good')
  end
end
