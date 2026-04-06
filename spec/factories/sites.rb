# == Schema Information
#
# Table name: sites
#
#  id          :bigint           not null, primary key
#  name        :string(255)
#  subtitle    :string(255)
#  description :text(65535)
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#

FactoryBot.define do
  factory :site do
    name { 'Test Site' }
    subtitle { 'A test site' }
    description { 'This is a test site for testing purposes' }
  end
end
