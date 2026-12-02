class AddIndexToPostsCreatedAt < ActiveRecord::Migration[8.0]
  def change
    # タイムライン（みんなの投稿を新着順で出す）を爆速にする単体の索引
    add_index :posts, :created_at
  end
end
