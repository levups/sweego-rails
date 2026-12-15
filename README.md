# Sweego Rails

Sends Action Mailer emails through the [Sweego](https://www.sweego.io) API instead of SMTP, and verifies the
webhooks Sweego posts back. Built on the [sweego](https://github.com/levups/sweego-ruby) gem.

```ruby
gem "sweego-rails"
```

Not an official Sweego library: it is written and maintained by Level UP Solutions.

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

A template built in Sweego replaces the mailer's views:

```ruby
def welcome
  sweego_template "8f2c...", first_name: params[:customer].first_name
  mail to: params[:customer].email, subject: "Welcome", body: ""
end
```

After delivery, `message.sweego_delivery` holds Sweego's `transaction_id` and `swg_uids`.

### Retries

`deliver_later` runs in `ActionMailer::MailDeliveryJob`. Retry what may succeed later, drop what never will:

```ruby
# config/initializers/sweego.rb
Rails.application.config.to_prepare do
  ActionMailer::MailDeliveryJob.retry_on(Sweego::TransientError, wait: :polynomially_longer, attempts: 10)
  ActionMailer::MailDeliveryJob.discard_on(Sweego::InvalidRequestError, Sweego::InvalidMessageError) do |job, exception|
    Rails.error.report(exception, handled: true)
  end
end
```

A discarded email is lost: report it, as above, rather than drop it silently.

## Webhooks

```ruby
# config/application.rb: the base64 secret of each Sweego webhook that posts to the app
config.sweego.webhook_secrets = Rails.application.credentials.sweego_webhook_secrets

# config/routes.rb
post "sweego/events", to: "sweego_events#create"

# app/controllers/sweego_events_controller.rb
class SweegoEventsController < ActionController::API
  include Sweego::Rails::WebhookVerification

  def create
    Bounce.record(sweego_event) if sweego_event.hard_bounce?
    head :ok
  end
end
```

An unsigned or stale request gets a 401, a signed body that is not an event a 400; the action only sees verified
events. Sweego delivers each event at least once: deduplicate on `sweego_event.idempotency_key`. Override
`sweego_webhook_secrets` in the controller when the secrets depend on the request.

## License

MIT, by Level UP Solutions.
