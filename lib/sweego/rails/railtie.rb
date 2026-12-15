# frozen_string_literal: true

module Sweego
  module Rails
    class Railtie < ::Rails::Railtie
      config.sweego = ActiveSupport::OrderedOptions.new
      config.sweego.webhook_secrets = []

      # Before set_configs, so that config.action_mailer.sweego_settings finds its setter.
      initializer "sweego.action_mailer", before: "action_mailer.set_configs" do
        ActiveSupport.on_load(:action_mailer) { Sweego::Rails.install_delivery_method }
      end
    end
  end
end
