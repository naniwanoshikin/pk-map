# frozen_string_literal: true

class PostsController < ApplicationController
  before_action :authenticate_user!, only: %i[create destroy new]
  before_action :set_post, only: :show
  before_action :set_current_user_post, only: :destroy

  # 投稿詳細
  def show
    # キャッシュ判定用の材料
    etag_items = [
      @post, # 投稿本体
      current_user,
      (helpers.unchecked_notifications.size if user_signed_in?), # 通知数
    ]
    # 上記のどれか1つでも変わっていれば中身を実行、変わっていなければ304を即答（現状、開発は304にできず...本番環境のみ適用？）
    if stale?(etag: etag_items, last_modified: @post.updated_at, public: false)
      # 投稿に対するレビュー集
      @reviews = @post.reviews.recent.includes(:user, :goods, :bads)
      # レビューを新規作成
      @review = if user_signed_in?
                  current_user.reviews.build
                else
                  Review.new
                end
    end
  end

  # 投稿フォーム
  def new
    @post = current_user.posts.build
  end

  # 投稿する
  def create
    @post = current_user.posts.build(post_params)
    if @post.save
      redirect_to root_url, notice: 'スポット情報が追加されました'
    else
      render :new, status: :unprocessable_content # Rails7 422エラー
    end
  end

  def destroy
    @post.destroy
    respond_to do |format|
      format.turbo_stream do
        flash.now[:alert] = '投稿を削除しました'
        # ホーム画面から削除したら
        @feed_items = fetch_updated_feed if params[:from_timeline_feed] == 'true'
      end
      # 投稿詳細画面から削除したら
      format.html { redirect_to root_url, alert: '投稿を削除しました', status: :see_other }
    end
  end

  private

  # create
  def post_params
    params.expect(
      post: [
        :content,
        :address,
        :spot_quality, # radio
        { spot_type: [] } # checkbox
      ]
    )
  end

  # 投稿のない詳細画面は表示できない show
  def set_post
    @post = Post.includes(:user).find_by(id: params[:id])
    redirect_to root_url if @post.nil?
  end

  # 他人の投稿は削除できない destroy
  def set_current_user_post
    @post = current_user.posts.find_by(id: params[:id])
    redirect_to root_url if @post.nil?
  end

  # 削除後のタイムライン6件を取得（空になった2ページ目以降は1つ前のページへ戻す）
  def fetch_updated_feed
    base_feed = current_user.feed.includes(:user, :reviews)
    # 今いるページ (0ページは存在しない = 1ページ目になる)
    current_page = [params[:page].to_i, 1].max

    items = base_feed.page(current_page).per(6)
    # 1つ前のページ（例: 5ページ目→4ページ目）に戻す
    items.to_a.empty? && current_page > 1 ? base_feed.page(current_page - 1).per(6) : items
  end
end
