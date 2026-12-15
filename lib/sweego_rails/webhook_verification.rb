# frozen_string_literal: true

module SweegoRails
  # In the controller Sweego posts its webhooks to: refuses an unsigned request, and hands the signed one
  # to the action as `sweego_event`. Secrets come from `config.sweego.webhook_secrets`.
  module WebhookVerification
    extend ActiveSupport::Concern

    included do
      # ActionController::API has no forgery protection to skip.
      skip_forgery_protection if respond_to?(:skip_forgery_protection)
      before_action :verify_sweego_signature
      private attr_reader :sweego_event
    end

    private

    def verify_sweego_signature
      @sweego_event = Sweego::Webhook.verify!(
        headers: request.headers,
        body: request.raw_post,
        secrets: sweego_webhook_secrets
      )
    rescue Sweego::Webhook::InvalidSignatureError
      head :unauthorized
    rescue Sweego::Webhook::InvalidPayloadError
      head :bad_request
    end

    # Override it when the secrets depend on the request.
    def sweego_webhook_secrets
      Rails.application.config.sweego.webhook_secrets
    end
  end
end
