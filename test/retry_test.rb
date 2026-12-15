# frozen_string_literal: true

require "test_helper"

class RetriedMailer < ActionMailer::Base
  def hello
    mail(from: "alice@example.com", to: "bob@example.com", subject: "Hello", body: "Hi")
  end
end

# The README's recipe: retry_on and discard_on take Sweego's error classes and the TransientError module.
class RetryingDeliveryJob < ActionMailer::MailDeliveryJob
  retry_on Sweego::TransientError, wait: 0, attempts: 2
  discard_on Sweego::InvalidRequestError, Sweego::InvalidMessageError, Sweego::UnreadableAnswerError
end

RetriedMailer.delivery_job = RetryingDeliveryJob

class RetryTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  # The app runs :async; TestHelper swaps this adapter in for each test only.
  def queue_adapter_for_test
    ActiveJob::QueueAdapters::TestAdapter.new
  end

  def test_a_server_error_is_retried_until_the_send_succeeds
    stub_request(:post, SEND_URL).to_return({status: 502, body: "Bad Gateway"}, {body: '{"transaction_id":"t-1"}'})

    perform_enqueued_jobs { RetriedMailer.hello.deliver_later }

    assert_requested(:post, SEND_URL, times: 2)
  end

  def test_an_invalid_request_is_dropped_without_retry
    stub_request(:post, SEND_URL).to_return(status: 422, body: '{"detail":[]}')

    perform_enqueued_jobs { RetriedMailer.hello.deliver_later }

    assert_requested(:post, SEND_URL, times: 1)
  end
end
