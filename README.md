# Sweego Rails

Sends Action Mailer emails through the [Sweego](https://www.sweego.io) API instead of SMTP, and verifies the
webhooks Sweego posts back. Built on the [sweego](https://github.com/levups/sweego-ruby) gem.

```ruby
gem "sweego-rails"
```

Not an official Sweego library: it is written and maintained by Level UP Solutions. Version 0.1 follows Sweego's
documentation and has not yet been run against the live API.

The guide, from creating your API key to moving off Sweego SMTP without downtime, is on the website:
<https://levups.github.io/sweego-rails/>.

## Install with a coding agent

Paste this prompt in Claude Code, Cursor, Codex or another coding agent, from your app's folder:

```text
Add the sweego-rails gem to this Rails app, so that Action Mailer sends its emails through the Sweego API instead of SMTP.

Read https://levups.github.io/sweego-rails/llms-full.txt first and follow it. Then:
- Keep the delivery method this app uses today in development and test.
- Read the Sweego API key from Rails credentials. Never print it, commit it or ask me to paste it here: tell me the command that lets me add it myself.
- Make the switch in production reversible with one setting, as the guide's "Moving from Sweego SMTP" section shows.
- Retry Sweego's temporary errors in deliver_later, and report the emails it drops with Rails.error.
- If the app should know about bounces and complaints, add the webhook route, a controller including SweegoRails::WebhookVerification, and a test that posts a signed event.
- Run the tests and the linters. Do not send real emails and do not touch production.

When you are done, list what I still have to do in Sweego's dashboard.
```

Coding agents can start from <https://levups.github.io/sweego-rails/llms.txt>, or read this README and the guide as one
Markdown file: <https://levups.github.io/sweego-rails/llms-full.txt>.

## Sending

```ruby
# config/environments/production.rb
config.action_mailer.delivery_method = :sweego
config.action_mailer.sweego_settings = {api_key: Rails.application.credentials.sweego_api_key}
```

Mailers stay as they are. Inside an action, `sweego_options` sets Sweego's options for that email (the list is in
[sweego's README](https://github.com/levups/sweego-ruby#with-the-mail-gem)):

```ruby
class OrdersMailer < ApplicationMailer
  def shipped
    sweego_options campaign_tags: ["order-shipped"], campaign_type: "transac"
    mail to: params[:order].email, subject: "Your order shipped"
  end
end
```

An unknown option raises `ArgumentError` when the action or its deliver callbacks run. `deliver_later` runs both in the
job, and `assert_enqueued_email_with` runs neither: give each action a mailer test that delivers the email with
`deliver_now`, on the `:test` delivery method, and a typo fails there.

A template built in Sweego replaces the mailer's views:

```ruby
def welcome
  sweego_template "8f2c...", first_name: params[:customer].first_name
  mail to: params[:customer].email, subject: "Welcome", body: ""
end
```

After delivery, `message.sweego_delivery` holds Sweego's `transaction_id` and `swg_uids`.

### Retries

`deliver_later` runs in `ActionMailer::MailDeliveryJob`. Retry what may succeed later, drop what never will, and let a
wrong key or a restricted account fail until you fix it:

```ruby
# config/initializers/sweego.rb
Rails.application.config.to_prepare do
  ActionMailer::MailDeliveryJob.retry_on(Sweego::TransientError, wait: :polynomially_longer, attempts: 10)
  ActionMailer::MailDeliveryJob.discard_on(
    Sweego::InvalidRequestError,
    Sweego::InvalidMessageError,
    Sweego::UnreadableAnswerError # Sweego accepted it: a retry would send it twice
  ) do |job, exception|
    Rails.error.report(exception, handled: true)
  end
end
```

A discarded email is lost, except after `Sweego::UnreadableAnswerError`, where Sweego accepted it but answered
something unreadable: report it, as above, rather than drop it silently. `Sweego::AuthenticationError` (401) and
`Sweego::ForbiddenError` (403) are neither retried nor dropped: the job fails and stays in your queue, to retry once
the key or the account is fixed.

## Webhooks

```ruby
# config/environments/production.rb, next to sweego_settings (test.rb sets its own):
# the base64 secret of each Sweego webhook that posts to the app
config.sweego.webhook_secrets = Rails.application.credentials.sweego_webhook_secrets

# config/routes.rb
post "sweego/events", to: "sweego_events#create"

# app/controllers/sweego_events_controller.rb
class SweegoEventsController < ActionController::API
  include SweegoRails::WebhookVerification

  def create
    if SweegoEventJob.perform_later(sweego_event.payload)
      head :ok
    else
      head :service_unavailable
    end
  end
end
```

An unsigned or stale request gets a 401, a signed body that is not an event a 400; the action only sees verified
events. The action answers 2xx only once the event is queued, so that Sweego sends it again if queueing fails. Sweego
delivers each event at least once: the job deduplicates on the event's `idempotency_key`, under a unique index, in the
same transaction as its work ([the guide](https://levups.github.io/sweego-rails/guide.html#webhooks) shows it). Override
`sweego_webhook_secrets` in the controller when the secrets depend on the request. In tests,
`Sweego::Webhook.signature(id:, timestamp:, body:, secret:)` returns the signature Sweego would send.

## Development

```sh
bundle install
bundle exec rake test                                            # latest Rails
BUNDLE_GEMFILE=gemfiles/rails_8_0.gemfile bundle exec rake test  # Rails 8.0
bundle exec rubocop
bundle exec rake docs:highlight                                  # after editing a code block in docs/
bundle exec rake docs:llms                                       # after editing the README or docs/
```

[CONTRIBUTING.md](CONTRIBUTING.md) says what a pull request needs.

## License

MIT, by Level UP Solutions.
