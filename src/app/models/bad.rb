# frozen_string_literal: true

class Bad < ApplicationRecord
  belongs_to :user
  belongs_to :review, touch: true
end
