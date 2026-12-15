# frozen_string_literal: true

require "test_helper"

class WelcomeMailer < ActionMailer::Base
  default from: "Alice <alice@example.com>"

  def welcome
    sweego_options campaign_tags: ["welcome"], campaign_type: "transac"
    mail(to: "bob@example.com", subject: "Welcome", body: "Hi Bob")
  end

  def templated
    sweego_template "tpl-1", first_name: "Bob"
    mail(to: "bob@example.com", subject: "Welcome", body: "")
  end
end

class StagingMailer < ActionMailer::Base
  before_action { sweego_options dry_run: true }
  before_deliver { sweego_options track_opens: false }

  def hello
    sweego_options campaign_tags: ["hello"]
    mail(from: "alice@example.com", to: "bob@example.com", subject: "Hi", body: "Hi")
  end

  def nothing
  end
end

class DeliveryMethodTest < Minitest::Test
  def test_action_mailer_sends_through_the_api_with_the_configured_key
    stub_send

    message = WelcomeMailer.welcome.deliver_now

    assert_requested(:post, SEND_URL, headers: {"Api-Key" => "key"})
    assert_equal "t-1", message.sweego_delivery.transaction_id
  end

  def test_the_mailer_sets_sweego_options
    stub_send

    WelcomeMailer.welcome.deliver_now

    payload = sent_payload
    assert_equal({"email" => "alice@example.com", "name" => "Alice"}, payload["from"])
    assert_equal "Hi Bob", payload["message-txt"]
    assert_equal ["welcome"], payload["campaign-tags"]
    assert_equal "transac", payload["campaign-type"]
  end

  def test_a_misspelled_option_fails_in_the_mailer_not_at_delivery
    mailer = Class.new(ActionMailer::Base) do
      def misspelled
        sweego_options tag: "welcome"
        mail(from: "alice@example.com", to: "bob@example.com", subject: "Hi", body: "Hi")
      end
    end

    assert_raises(ArgumentError) { mailer.misspelled.message }
  end

  def test_options_set_in_callbacks_and_the_action_merge
    stub_send

    StagingMailer.hello.deliver_now

    payload = sent_payload
    assert_equal true, payload["dry-run"]
    assert_equal false, payload["tracking_open"]
    assert_equal ["hello"], payload["campaign-tags"]
  end

  def test_a_deliver_callback_on_an_action_without_mail_sends_nothing
    StagingMailer.nothing.deliver_now

    assert_not_requested(:post, SEND_URL)
  end

  def test_a_template_sends_its_id_and_variables_without_a_body
    stub_send

    WelcomeMailer.templated.deliver_now

    payload = sent_payload
    assert_equal "tpl-1", payload["template-id"]
    assert_equal({"first_name" => "Bob"}, payload["variables"])
    refute payload.key?("message-txt")
  end
end
