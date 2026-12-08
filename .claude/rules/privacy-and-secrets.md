# Privacy and secrets (always loaded — keep it short)
- No secrets, tokens, passwords or API keys in code, tests, fixtures, logs or commit messages. Configuration comes from environment or the secret store.
- Personal data (passport number, date of birth, phone, e-mail) is encrypted at rest with `shared.crypto.FieldEncryptor`, never logged and never placed in events.
- Test and fixture data is fake.
