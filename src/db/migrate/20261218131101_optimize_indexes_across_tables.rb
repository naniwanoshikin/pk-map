class OptimizeIndexesAcrossTables < ActiveRecord::Migration[8.1]
  def change
    # 複合インデックス
    # (layouts/circle)_未読バッジ用 全ページ共通
    add_index :notifications, %i[visited_id checked]
    # (notifications/index)_新着順用
    add_index :notifications, %i[visited_id created_at]

    # 左端の列が同じ複合インデックスに役割を統合できる単一インデックスを削除（棚卸し）
    # ・上記の通知用
    remove_index :notifications, :visited_id
    # ・過去のもの
    remove_index :posts, :user_id
    remove_index :goods, :user_id
    remove_index :bads, :user_id
    remove_index :relationships, :follower_id
  end
end
