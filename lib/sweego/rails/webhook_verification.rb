# frozen_string_literal: true

module Sweego
  module Rails
    # In the controller Sweego posts its webhooks to: refuses an unsigned request, and hands the signed one
    # to the action as `sweego_event`. Secrets come from `config.sweego.webhook_secrets`.
    module WebhookVerification
      extend ActiveSupport::Concern

      included do
        skip_forgery_protection if respond_to?(:skip_forgery_protection)
        before_action :verify_sweego_signature
        attr_reader :sweego_event
        private :sweego_event
      end

      private

      def verify_sweego_signature
        @sweego_event = Sweego::Webhook.verify!(
          id: request.headers["webhook-id"],
          timestamp: request.headers["webhook-timestamp"],
          signature: request.headers["webhook-signature"],
          body: request.raw_post,
          secrets: sweego_webhook_secrets
        )
      rescue Sweego::Webhook::InvalidSignatureError
        head :unauthorized
      rescue JSON::ParserError, KeyError
        head :bad_request
      end

      # Override it when the secrets depend on the request.
      def sweego_webhook_secrets
        ::Rails.application.config.sweego.webhook_secrets
      end
    end
  end
end
