class Admin::Articles::PublishesController < ApplicationController
  layout 'admin'

  before_action :set_article

  def update
    @article.published_at = Time.current unless @article.published_at?
    @article.state = @article.publishable? ? :published : :publish_wait
    # adjust_state を呼ぶ前の state を確認
    Rails.logger.debug '=== Before adjust_state ==='
    Rails.logger.debug { "published_at: #{@article.published_at}" }
    Rails.logger.debug { "Time.current: #{Time.current}" }
    Rails.logger.debug { "publishable?: #{@article.publishable?}" }
    Rails.logger.debug { "state: #{@article.state}" }

    # adjust_state を呼んだ後の state を確認
    Rails.logger.debug '=== After adjust_state ==='
    Rails.logger.debug { "state: #{@article.state}" }

    if @article.save
      flash[:notice] = if @article.publish_wait?
                         '公開待ちにしました'
                       else
                         '公開しました'
                       end
      redirect_to edit_admin_article_path(@article.uuid)
    else
      flash.now[:alert] = 'エラーがあります。確認してください。'

      @article.state = @article.state_was if @article.state_changed?
      render 'admin/articles/edit'
    end
  end

  private

  def set_article
    @article = Article.find_by!(uuid: params[:article_uuid])
  end
end
