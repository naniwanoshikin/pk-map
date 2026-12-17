# frozen_string_literal: true

class GoodsController < ApplicationController
  before_action :authenticate_user!

  # 高評価する
  def create
    @review = Review.find(params.expect(:review))

    current_user.good(@review)

    apply_good_and_notify

    respond_to do |format|
      format.html { redirect_back_or_to(root_url) }
      format.turbo_stream
    end
  end

  # 高評価を解除
  def destroy
    # 自分の高評価のみ対象 & 連打対策
    good = current_user.goods.find_by(id: params[:id])
    return head :no_content unless good

    @review = good.review
    good.delete # トランザクション省略
    # 解除時もキャッシュを更新
    @review.refresh_cache

    respond_to do |format|
      format.html { redirect_back_or_to(root_url) }
      format.turbo_stream
    end
  end

  private

  def apply_good_and_notify
    # @reviewを既に低評価していれば自動解除 SQL対策
    deleted_bads = current_user.bads.delete_by(review_id: @review.id)
    # 低評価が消えたときもキャッシュを更新
    @review.refresh_cache if deleted_bads.positive?
    # @review した人に通知
    current_user.notify_to_good!(@review)
  end
end
