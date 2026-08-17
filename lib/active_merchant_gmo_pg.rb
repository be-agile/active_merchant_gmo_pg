# frozen_string_literal: true

require 'active_merchant'
require 'gmo'
require 'active_merchant_gmo_pg/version'
require 'active_merchant_gmo_pg/engine' if defined?(Rails)
require 'active_merchant/billing/gateways/gmo_pg'

module ActiveMerchantGmoPg
end
