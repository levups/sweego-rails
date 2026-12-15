# frozen_string_literal: true

require "test_helper"

class SweegoEventsController < ActionController::Base
  include SweegoRails::WebhookVerification

  def create
    render plain: "#{sweego_event.type} #{sweego_event.swg_uid}"
  end
end

class WebhookVerificationTest < ActionDispatch::IntegrationTest
  BODY = '{"event_type":"delivered","swg_uid":"02-1"}'

  def post_webhook(body: BODY, signature: sign(body))
    timestamp = Time.now.to_i.to_s
    headers = {"webhook-id" => "msg_1", "webhook-timestamp" => timestamp, "webhook-signature" => signature}
    post "/sweego/events", params: body, headers: headers.merge("Content-Type" => "application/json")
  end

  def sign(body)
    secret = Rails.application.config.sweego.webhook_secrets.first
    Sweego::Webhook.signature(id: "msg_1", timestamp: Time.now.to_i, body:, secret:)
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
    body = '{"swg_uid":"02-1"}'
    post_webhook(body:, signature: sign(body))

    assert_response :bad_request
  end

  def test_keeps_the_event_out_of_the_routable_actions
    refute_includes SweegoEventsController.action_methods, "sweego_event"
  end
end
