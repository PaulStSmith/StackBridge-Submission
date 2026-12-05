#!/usr/bin/env bash
# Build and boot the actual production release against the disposable CI database.
# No real email is sent and no OAuth or inference provider credentials are used.
set -euo pipefail
docker build -t stackbridge-ci .
ci_env_file="${RUNNER_TEMP:?}/stackbridge-ci.env"
cat > "$ci_env_file" <<'ENV'
DATABASE_URL=postgres://postgres:postgres@localhost:5432/stack_bridge_test
DATABASE_SSL=false
PHX_HOST=localhost
SECRET_KEY_BASE=synthetic-ci-secret-not-for-deployment-0123456789abcdefghijklmnopqrstuvwxyz
SMTP_HOST=mail.invalid
SMTP_USERNAME=synthetic
SMTP_PASSWORD=synthetic
MAIL_FROM=demo@example.com
ENV
# Migrate with the release itself, then run its normal entry point as a non-root user.
docker run --rm --network host --env-file "$ci_env_file" stackbridge-ci /app/bin/migrate
docker run -d --name stackbridge-ci --network host --env-file "$ci_env_file" stackbridge-ci
trap 'docker logs stackbridge-ci; docker rm -f stackbridge-ci; rm -f "$ci_env_file"' EXIT
curl --fail --retry 20 --retry-connrefused --retry-delay 2 --retry-max-time 45 http://localhost:4000/health
curl --fail --silent http://localhost:4000/library > /dev/null
# Private paths must still redirect rather than returning a shared learner workspace.
test "$(curl --silent --output /dev/null --write-out '%{http_code}' http://localhost:4000/)" = '302'

# Exercise the bundled tokenizer and persistent ledger in the running release,
# proving these safeguards survive packaging without contacting a model.
docker exec stackbridge-ci /app/bin/stack_bridge rpc '7 = StackBridge.Coach.Tokenizer.count("2 + 2 = 4"); {:ok, 0} = StackBridge.Coach.Budget.reserved_cents()'
