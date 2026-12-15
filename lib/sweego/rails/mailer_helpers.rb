# frozen_string_literal: true

module Sweego
  module Rails
    # Inside a mailer action, before or after `mail`.
    module MailerHelpers
      # `sweego_options campaign_tags: ["welcome"], campaign_type: "transac"`
      def sweego_options(**options)
        message.sweego_options.merge!(options)
      end

      # Sends a template built in Sweego instead of the mailer's views: call `mail` with `body: ""`.
      def sweego_template(template_id, **variables)
        sweego_options(template_id:, variables:)
      end
    end
  end
end
