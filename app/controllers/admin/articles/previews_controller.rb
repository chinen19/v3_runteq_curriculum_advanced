class Admin::Articles::PreviewsController < ApplicationController
  skip_before_action :require_login

  before_action :preview!

  def show
    @article = Article.find_by!(uuid: params[:article_uuid])
    @article.body = @article.build_body(self)
    
    # JavaScriptの読み込みを完全に無効化
    @disable_javascript = true
    
    render layout: false
  end
end
