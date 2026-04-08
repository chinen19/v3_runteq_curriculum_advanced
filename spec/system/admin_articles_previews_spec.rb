require 'rails_helper'

RSpec.describe 'AdminArticlesPreview', type: :system do
  let(:admin) { create :user, :admin }
  before do
    login(admin)
  end
  describe '記事作成画面で画像ブロックを追加' do
    context '画像を添付せずにプレビューを閲覧' do
      it '正常に表示される', js: true, skip: 'CI environment does not support JavaScript driver' do
        
        # JavaScriptが必要な操作を実行
        click_link '記事'
        visit admin_articles_path
        click_link '新規作成'
        fill_in 'タイトル', with: 'テスト記事'
        fill_in 'スラッグ', with: 'test'
        click_button('登録する')
        click_link 'ブロックを追加する'
        click_link '画像'
        
        # 作成された記事のuuidを取得
        article_uuid = current_path.split('/').last
        
        # プレビューはrack_testで確認(リンククリックを避ける)
        using_wait_time(0) do
          Capybara.current_driver = :rack_test
          visit admin_article_preview_path(article_uuid)
          
          expect(page).not_to have_content("Nil location provided. Can't build URI"), 'エラーページが表示されています'
          expect(page).to have_content('テスト記事'), 'プレビューページが正しく表示されていません'
          
          Capybara.use_default_driver
        end
      end
    end
  end

  describe '記事作成画面でテキストブロックを追加' do
    let(:article) { create :article }
    context 'テキストを入力せずにプレビューを閲覧' do
      it '記事プレビュー画面に遷移できることを確認', js: true, skip: 'CI environment does not support JavaScript driver' do
        
        article # ensure article is created
        visit edit_admin_article_path(article.uuid)
        click_link 'ブロックを追加する'
        click_link '文章'
        
        # プレビューはrack_testで確認(リンククリックを避ける)
        using_wait_time(0) do
          Capybara.current_driver = :rack_test
          visit admin_article_preview_path(article.uuid)
          expect(page).to have_content(article.title), 'プレビューページが正しく表示されていません'
          expect(page).not_to have_content('no implicit conversion of nil into String'), 'プレビューページがエラー画面になっています'
          Capybara.use_default_driver
        end
      end
    end
  end
end
