class AddCompositeIndexesToReviews < ActiveRecord::Migration[8.1]
  def change
    # (users/show_reviews)_レビュー一覧（user_id絞り込み + created_at降順）用
    add_index :reviews, %i[user_id created_at], order: { created_at: :desc }
    # (posts/show)_レビュー一覧（post_id絞り込み + created_at降順）用
    add_index :reviews, %i[post_id created_at], order: { created_at: :desc }

    # 左端の列が同じで役目が重複する単一インデックスを棚卸し（削除）
    remove_index :reviews, :user_id
    remove_index :reviews, :post_id
  end
end
