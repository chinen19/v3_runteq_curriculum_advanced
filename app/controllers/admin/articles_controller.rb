class Admin::ArticlesController < ApplicationController
  layout 'admin'

  before_action :set_article, only: %i[edit update destroy]

  def index
    authorize(Article)

    @search_articles_form = SearchArticlesForm.new(search_params)
    @articles = @search_articles_form.search.order(id: :desc).page(params[:page]).per(25)
  end

  def new
    @article = Article.new
  end

  def create
    authorize(Article)

    @article = Article.new(article_params)
    @article.state = :draft

    if @article.save
      redirect_to edit_admin_article_path(@article.uuid)
    else
      render :new
    end
  end

  def edit
    authorize(@article)
  end

  def update
    authorize(@article)
    # assign_attributes の前の状態を確認
    Rails.logger.debug '=== Before assign_attributes ==='
    Rails.logger.debug { "state: #{@article.state}" }
    Rails.logger.debug { "state_before_type_cast: #{@article.state_before_type_cast}" }

    @article.assign_attributes(article_params)

    # assign_attributes の直後の状態を確認
    Rails.logger.debug '=== After assign_attributes ==='
    Rails.logger.debug { "state: #{@article.state}" }
    Rails.logger.debug { "state_before_type_cast: #{@article.state_before_type_cast}" }
    Rails.logger.debug { "changed?: #{@article.changed?}" }
    Rails.logger.debug { "changes: #{@article.changes.inspect}" }

    @article.adjust_state
    # デバッグログを追加
    Rails.logger.debug '=== After adjust_state (ArticlesController#update) ==='
    Rails.logger.debug { "state: #{@article.state}" }
    if @article.save
      flash[:notice] = '更新しました'
      redirect_to edit_admin_article_path(@article.uuid)
    else
      render :edit
    end
  end

  def destroy
    authorize(@article)

    @article.destroy

    redirect_to admin_articles_path
  end

  private

  def article_params
    params.require(:article).permit(
      :title,
      :body,
      :description,
      :slug,
      :state,
      :published_at,
      :eye_catch,
      :eyecatch_width,
      :eyecatch_align,
      :category_id,
      :author_id, tag_ids: []
    )
  end

  def search_params
    Rails.logger.debug '=== set_article ==='
    Rails.logger.debug { "params[:uuid]: #{params[:uuid]}" }
    Rails.logger.debug { "params[:uuid].class: #{params[:uuid].class}" }
    params[:q]&.permit(:title, :category_id, :author_id, :body, :tag_id)
  end

  def set_article
    @article = Article.find_by!(uuid: params[:uuid])
    # デバッグログを追加
    Rails.logger.debug '=== set_article ==='
    Rails.logger.debug { "state: #{@article.state}" }
    Rails.logger.debug { "state_before_type_cast: #{@article.state_before_type_cast}" }
    Rails.logger.debug { "published_at: #{@article.published_at}" }
  end
end
