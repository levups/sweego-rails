# frozen_string_literal: true

require "test_helper"

class SweegoEventsController < ActionController::Base
  include Sweego::Rails::WebhookVerification

  def create
    render plain: "#{sweego_event.type} #{sweego_event.swg_uid}"
  end
end

class WebhookVerificationTest < Minitest::Test
  BODY = '{"event_type":"delivered","swg_uid":"02-1"}'

  def post_webhook(body: BODY, signature: sign(body), timestamp: Time.now.to_i)
    env = Rack::MockRequest.env_for(
      "/sweego/events",
      :method => "POST",
      :input => body,
      "CONTENT_TYPE" => "application/json",
      "HTTP_WEBHOOK_ID" => "msg_1",
      "HTTP_WEBHOOK_TIMESTAMP" => timestamp.to_s,
      "HTTP_WEBHOOK_SIGNATURE" => signature
    )
    Rails.application.call(env)
  end

  def sign(body, timestamp = Time.now.to_i)
    secret = Base64.decode64(Rails.application.config.sweego.webhook_secrets.first)
    Base64.strict_encode64(OpenSSL::HMAC.digest("SHA256", secret, "msg_1.#{timestamp}.#{body}"))
  end

  def test_hands_a_signed_webhook_to_the_action
    status, _headers, body = post_webhook

    assert_equal 200, status
    assert_equal "delivered 02-1", body.to_enum.to_a.join
  end

  def test_refuses_a_forged_webhook
    status, = post_webhook(signature: "forged")

    assert_equal 401, status
  end

  def test_refuses_a_signed_body_that_is_not_an_event
    body = '{"swg_uid":"02-1"}'
    status, = post_webhook(body:, signature: sign(body))

    assert_equal 400, status
  end
end
