# Changelog

## [Unreleased]

## [0.2.0] — 2026-12-16

Follows sweego 0.2.0, whose helpers shorten the recipes.

**Changed**

- Requires sweego 0.2: `~> 0.1.1` kept apps on sweego 0.1.
- The retry recipe drops what sending again cannot help with `discard_on Sweego::FinalError`, instead of listing three classes; the webhook job rebuilds its event with `Sweego::Webhook::Event.from_payload`, and the tests sign webhooks with `Sweego::Webhook.signed_headers`.

## [0.1.0] — 2026-12-16

The first version: Action Mailer sends through the Sweego API instead of SMTP, and a controller trusts the webhooks Sweego posts back. It requires the `sweego` gem 0.1.1 or later and Rails 8.1.

**New**

- A `:sweego` delivery method for Action Mailer, set up by the gem: `config.action_mailer.delivery_method = :sweego` and an API key. Each sent message carries its `sweego_delivery`: the transaction id, the message ids and the credit left.
- `sweego_options` and `sweego_template` in mailers add campaigns, tags, templates and their variables, open tracking, expiry and dry runs. A misspelled option raises as soon as the action or its deliver callbacks run.
- `SweegoRails::WebhookVerification`, a controller concern, answers 401 to a webhook Sweego did not sign and 400 to a body that is not an event, and hands the action a `sweego_event`. `config.sweego.webhook_secrets` takes one secret or several, for a rotation.
- Errors say what to do with a failed send: retry `Sweego::TransientError` (a timeout, a 429, a 5xx), discard `Sweego::InvalidRequestError` and `Sweego::InvalidMessageError`, never resend `Sweego::UnreadableAnswerError` (the email went out), and let `Sweego::AuthenticationError` and `Sweego::ForbiddenError` wait in the queue until the key or the account is fixed.

[Unreleased]: https://github.com/levups/sweego-rails/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/levups/sweego-rails/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/levups/sweego-rails/releases/tag/v0.1.0
