class AddEyecatchConfigToArticles < ActiveRecord::Migration[7.0]
  def change
    add_column :articles, :eyecatch_align, :integer
    add_column :articles, :eyecatch_width, :integer
  end
end
