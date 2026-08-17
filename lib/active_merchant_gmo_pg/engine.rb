# frozen_string_literal: true

module ActiveMerchantGmoPg
  class Engine < Rails::Engine
    engine_name 'active_merchant_gmo_pg'

    config.autoload_paths += Dir["#{config.root}/lib"]

    initializer 'active_merchant_gmo_pg.register_gateway' do |_app|
      require 'active_merchant/billing/gateways/gmo_pg'
    end
  end
end
