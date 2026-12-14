# frozen_string_literal: true

module UsersHelper
  # 5種類の自動生成イラスト一覧
  GRAVATAR_DEFAULTS = %w[identicon monsterid wavatar retro robohash].freeze

  # プロフ画像
  def gravatar_for(user, size: 80)
    gravatar_id = Digest::MD5.hexdigest(user.email.downcase)
    default_type = GRAVATAR_DEFAULTS[user.id.to_i % GRAVATAR_DEFAULTS.size]
    gravatar_url = "https://secure.gravatar.com/avatar/#{gravatar_id}?s=#{size}&d=#{default_type}"
    image_tag(
      gravatar_url,
      alt: user.name,
      class: 'gravatar rounded-circle',
      width: size,
      height: size,
      loading: 'lazy'
    )
  end
end
