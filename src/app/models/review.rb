# frozen_string_literal: true

class Review < ApplicationRecord
  scope :recent, -> { order(created_at: :desc) }
  belongs_to :user, counter_cache: true # SQL対策
  belongs_to :post, counter_cache: true, touch: true # SQL対策 & キャッシュ自動更新

  # 高, 低評価 / 通知
  has_many :goods, dependent: :delete_all
  has_many :bads, dependent: :delete_all
  has_many :notifications, dependent: :delete_all
  # reviewを高評価したユーザー seedのみ
  has_many :good_users, through: :goods, source: :user

  # score : 1 ~ 5 の整数ok / 0 はエラー
  validates :score, numericality: { only_integer: true, in: 1..5 }

  # 評価の削除時に親のPostを含めて更新日時を最新化 Good/Bad(C)
  def refresh_cache
    touch # rubocop:disable Rails/SkipsModelValidations
  end
end
