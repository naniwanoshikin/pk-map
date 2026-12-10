# frozen_string_literal: true

class UsersController < ApplicationController
  # ログインを要求
  before_action :authenticate_user!, only: %i[destroy following followers]
  before_action :set_user, only: %i[show show_reviews following followers]
  before_action :set_my_relationships, only: %i[index following followers]
  before_action :admin_user, only: :destroy

  # ユーザー一覧
  def index
    # 検索
    @q = User.ransack(params[:q])
    @users = @q.result.order(:id).page(params[:page]).per(12).without_count
  end

  def show
    @posts = @user.posts.recent.includes(:reviews).page(params[:page]).per(6).without_count

    respond_to do |format|
      format.html
      # ログイン後のリダイレクトに、非同期ページネーション(users/show.turbo_stream.erb)を優先されると、
      # #user_posts_listが存在せず、Turbo は「書き換える場所が見つからない！」と元の画面のままフリーズするため、
      # 「もっと見る」のときだけ非同期処理するよう分岐。
      format.turbo_stream if params[:page].present?
    end
  end

  # レビュー一覧
  def show_reviews
    @user_review_posts = @user.review_posts # userがレビューした投稿集 User(M) + INNER JOIN レビューの表も連結
                              .select('posts.*, reviews.created_at AS reviewed_at') # 投稿データ+レビュー日時(reviewd_at)だけを選ぶ
                              .preload(:reviews, :user) # 一括で先読み SQL対策
                              .order('reviews.created_at DESC') # レビュー順に並び替え
                              .page(params[:page]).per(6) # 小分け
                              .without_count # 「もっと見る」ボタン SQL対策
  end

  # 一覧共用
  def followers
    @title = 'フォロワー'
    @users = @user.followers.page(params[:page]).per(7)
    render 'show_follow'
  end

  def following
    @title = 'フォロー中'
    @users = @user.following.page(params[:page]).per(7)
    render 'show_follow'
  end

  # ユーザー削除 管理者 && indexからのみ
  def destroy
    User.find(params.expect(:id)).destroy
    redirect_to users_url, alert: 'ユーザーが削除されました', status: :see_other
  end

  private

  # 対象のユーザーを確認 SQL対策として分岐
  def set_user
    if user_signed_in? && current_user.id == params[:id].to_i
      @user = current_user
    else
      # (DB問い合わせ)
      @user = User.find_by(id: params[:id])
      redirect_to root_url if @user.nil?
    end
  end

  # フォロー中のデータを一括先読み (users/_follow_form) SQL対策
  def set_my_relationships
    @my_relationships = current_user.active_relationships.to_a if user_signed_in?
  end

  # 管理者かどうか確認
  def admin_user
    redirect_to(root_url) unless current_user.admin?
  end
end
