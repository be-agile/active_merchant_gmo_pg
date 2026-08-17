# frozen_string_literal: true

require_relative 'lib/active_merchant_gmo_pg/version'

Gem::Specification.new do |spec|
  spec.name = 'active_merchant_gmo_pg'
  spec.version = ActiveMerchantGmoPg::VERSION
  spec.authors = ['Be Agile']
  spec.email = ['dev@be-agile.jp']

  spec.summary = 'ActiveMerchant gateway for GMO Payment Gateway'
  spec.description = 'ActiveMerchant payment gateway implementation for GMO-PG (GMO Payment Gateway) supporting credit card processing with 3DS2.0'
  spec.homepage = 'https://github.com/be-agile/active_merchant_gmo_pg'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.1'

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir['{lib,spec}/**/*', 'MIT-LICENSE', 'Rakefile', 'README.md']
  end

  spec.require_paths = ['lib']

  spec.add_dependency 'activemerchant', '>= 1.100.0'
  spec.add_dependency 'gmo', '~> 0.5'
  spec.add_dependency 'rails', '>= 7.0'

  spec.add_development_dependency 'rspec', '~> 3.0'
  spec.add_development_dependency 'rubocop'
end
