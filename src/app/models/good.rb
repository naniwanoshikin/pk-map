# frozen_string_literal: true

class Good < ApplicationRecord
  belongs_to :user
  belongs_to :review, touch: true # いいねするとレビューの更新日時を自動更新
end
