# frozen_string_literal: true

require "minitest/autorun"
require "webmock/minitest"
require "rails"
require "action_controller/railtie"
require "action_mailer/railtie"
require "active_job/railtie"
require "sweego-rails"
require "action_dispatch/testing/integration"

class TestApp < Rails::Application
  config.load_defaults Rails::VERSION::STRING.to_f
  config.root = __dir__
  config.eager_load = false
  config.logger = Logger.new(nil)
  config.secret_key_base = "test"
  config.hosts.clear
  config.action_mailer.delivery_method = :sweego
  config.action_mailer.sweego_settings = {api_key: "key"}
  config.sweego.webhook_secrets = [["a webhook secret, as long as Sweego's own ones"].pack("m0")]
end
TestApp.initialize!
TestApp.routes.draw do
  post "/sweego/events", to: "sweego_events#create"
  post "/sweego/api_events", to: "sweego_api_events#create"
end

class Minitest::Test
  SEND_URL = "https://api.sweego.io/send"

  def stub_send
    body = JSON.generate(transaction_id: "t-1", swg_uids: {"bob@example.com" => "02-1"})
    stub_request(:post, SEND_URL).to_return(body:, headers: {"Content-Type" => "application/json"})
  end

  def sent_payload
    payload = nil
    assert_requested(:post, SEND_URL) { |request| payload = JSON.parse(request.body) }
    payload
  end
end
