require 'rails_helper'

RSpec.describe 'AdminArticlesPreview', type: :system do
  let(:admin) { create :user, :admin }
  let!(:category) { create :category, slug: 'test-category' }
  
  describe '記事作成画面で画像ブロックを追加' do
    context '画像を添付せずにプレビューを閲覧' do
      it '正常に表示される' do
        puts "========== DEBUG INFO =========="
        puts "Category ID: #{category.id}"
        puts "Category name: #{category.name}"
        puts "Category slug: #{category.slug}"
        puts "Category type: #{category.type}"
        puts "Category class: #{category.class}"
        puts "================================"
        
        login(admin)
        click_link '記事'
        visit admin_articles_path
        click_link '新規作成'
        
        fill_in 'タイトル', with: 'テスト記事'
        fill_in 'スラッグ', with: 'test'
        
        find('.btn-primary').click
        
        expect(page).to have_content('情報')
        
        select category.name, from: 'カテゴリー'
        
        find('.btn-primary').click
        
        # 記事の確認
        article = Article.last
        puts "========== ARTICLE INFO =========="
        puts "Article ID: #{article.id}"
        puts "Article title: #{article.title}"
        puts "Article slug: #{article.slug}"
        puts "Article category_id: #{article.category_id}"
        puts "Article category: #{article.category&.name}"
        puts "Article category slug: #{article.category&.slug}"
        puts "=================================="
        
        click_link 'ブロックを追加する'
        puts "========== AFTER CLICK 'ブロックを追加する' =========="
        puts "Current URL: #{current_url}"
        puts "=================================="
        
        # 「画像」リンクが存在するか確認
        if page.has_link?('画像')
          puts "========== '画像' LINK FOUND =========="
          
          # リンクのURLを確認
          image_link = find_link('画像')[:href]
          puts "Image link URL: #{image_link}"
          
          # ページ上のすべてのリンクを確認
          all_links = all('a')
          puts "All links count: #{all_links.count}"
          all_links.each_with_index do |link, index|
            puts "Link #{index}: text='#{link.text}' href='#{link[:href]}'"
          end
          puts "=================================="
          
          # 「画像」リンクを明示的に指定してクリック
          find_link('画像', href: /article_blocks/).click
          
          puts "========== AFTER CLICK '画像' =========="
          puts "Current URL: #{current_url}"
          puts "=================================="
        else
          puts "========== ERROR =========="
          puts "「画像」リンクが見つかりません"
          puts "Page HTML: #{page.html}"
          puts "=========================="
          fail '「画像」リンクが見つかりません'
        end
        
        # プレビューリンクが存在するか確認
        if page.has_link?('プレビュー')
          puts "========== PREVIEW LINK FOUND =========="
          preview_link = find_link('プレビュー')[:href]
          puts "Preview URL: #{preview_link}"
          puts "=================================="
          
          click_link 'プレビュー'
          puts "========== AFTER CLICK 'プレビュー' =========="
          puts "Current URL: #{current_url}"
          puts "=================================="
          
          switch_to_window(windows.last)
          
          puts "========== AFTER SWITCH TO NEW WINDOW =========="
          puts "Current URL: #{current_url}"
          puts "=================================="
          
          expect(page).not_to have_content("Nil location provided. Can't build URI"), 'エラーページが表示されています'
          expect(page).to have_content('テスト記事'), 'プレビューページが正しく表示されていません'
        else
          puts "========== ERROR =========="
          puts "プレビューリンクが見つかりません"
          puts "Page HTML: #{page.html}"
          puts "=========================="
          fail 'プレビューリンクが見つかりません'
        end
      end
    end
  end
end
