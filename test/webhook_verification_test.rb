# frozen_string_literal: true

require "test_helper"

class SweegoEventsController < ActionController::Base
  include SweegoRails::WebhookVerification

  def create
    render plain: "#{sweego_event.type} #{sweego_event.swg_uid}"
  end
end

class SweegoApiEventsController < ActionController::API
  include SweegoRails::WebhookVerification

  def create
    head :ok
  end
end

class WebhookVerificationTest < ActionDispatch::IntegrationTest
  BODY = '{"event_type":"delivered","swg_uid":"02-1"}'

  def post_webhook(body: BODY, timestamp: Time.now.to_i, signature: sign(body, timestamp), path: "/sweego/events")
    headers = {
      "Content-Type" => "application/json",
      "webhook-id" => "msg_1",
      "webhook-timestamp" => timestamp.to_s,
      "webhook-signature" => signature
    }
    post path, params: body, headers:
  end

  def sign(body, timestamp)
    secret = Rails.application.config.sweego.webhook_secrets.first
    Sweego::Webhook.signature(id: "msg_1", timestamp:, body:, secret:)
  end

  def test_hands_a_signed_webhook_to_the_action
    post_webhook

    assert_response :ok
    assert_equal "delivered 02-1", response.body
  end

  def test_refuses_a_forged_webhook
    post_webhook(signature: "forged")

    assert_response :unauthorized
  end

  def test_refuses_a_signed_body_that_is_not_an_event
    post_webhook(body: '{"swg_uid":"02-1"}')

    assert_response :bad_request
  end

  def test_works_in_an_api_controller
    post_webhook(path: "/sweego/api_events")

    assert_response :ok
  end

  def test_keeps_the_event_out_of_the_routable_actions
    refute_includes SweegoEventsController.action_methods, "sweego_event"
  end
end
