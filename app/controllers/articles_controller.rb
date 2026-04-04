class ArticlesController < ApplicationController
  skip_before_action :require_login
  def index
    @articles = if params[:tag_slug].present?
                  set_tag
                  @tag.articles
                elsif params[:author_slug].present?
                  set_author
                  @author.articles
                elsif params[:category_slug].present?
                  set_category
                  @category.articles
                else
                  hide_new_arrivals!
                  hide_pagination!
                  Article.all
                end

    @articles = @articles.new_arrivals.page(params[:page]).per(20)
  end

  def show
    Rails.logger.debug '========== ArticlesController#show DEBUG =========='
    Rails.logger.debug { "params[:article_slug] = #{params[:article_slug].inspect}" }
    Rails.logger.debug { "params[:category_slug] = #{params[:category_slug].inspect}" }
    Rails.logger.debug { "params[:format] = #{params[:format].inspect}" }
    Rails.logger.debug { "params全体 = #{params.inspect}" }
    Rails.logger.debug { "Request URL = #{request.url}" }
    Rails.logger.debug { "Request Referer = #{request.referer}" }
    Rails.logger.debug '==================================================='

    @category = Category.find_by(slug: params[:category_slug])

    if @category.present?
      @article = @category.articles.find_by!(slug: params[:article_slug])
    else
      @article = Article.find_by!(slug: params[:article_slug])
      @category = @article.category if @article
    end
  end

  private

  def set_tag
    @tag = Tag.find_by!(slug: params[:tag_slug])
    @title = @tag.name
  end

  def set_author
    @author = Author.find_by!(slug: params[:author_slug])
    @title = @author.name
  end

  def set_category
    @category = Category.find_by!(slug: params[:category_slug])
    @title = @category.name
  end

  def search_params
    # フォームからのパラメータを受け取る
    params.fetch(:q, {}).permit(:keyword)
  end
end
