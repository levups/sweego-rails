# frozen_string_literal: true

module SweegoRails
  class Railtie < Rails::Railtie
    config.sweego = ActiveSupport::OrderedOptions.new
    config.sweego.webhook_secrets = []

    # Before set_configs, so that config.action_mailer.sweego_settings finds its setter.
    initializer "sweego.action_mailer", before: "action_mailer.set_configs" do
      ActiveSupport.on_load(:action_mailer) do
        require "sweego/mail"
        add_delivery_method :sweego, Sweego::Mail::DeliveryMethod
        include SweegoRails::MailerHelpers
      end
    end
  end
end
