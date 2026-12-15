# frozen_string_literal: true

require "sweego"
require_relative "sweego_rails/version"

module SweegoRails
  autoload :MailerHelpers, "sweego_rails/mailer_helpers"
  autoload :WebhookVerification, "sweego_rails/webhook_verification"
end

require_relative "sweego_rails/railtie" if defined?(Rails::Railtie)
