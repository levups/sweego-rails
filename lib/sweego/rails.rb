# frozen_string_literal: true

require "sweego"
require "sweego/mail"
require_relative "rails/version"

module Sweego
  module Rails
    autoload :MailerHelpers, "sweego/rails/mailer_helpers"
    autoload :WebhookVerification, "sweego/rails/webhook_verification"

    def self.install_delivery_method
      ActionMailer::Base.add_delivery_method(:sweego, Sweego::Mail::DeliveryMethod)
      ActionMailer::Base.include(MailerHelpers)
    end
  end
end

require_relative "rails/railtie" if defined?(::Rails::Railtie)
