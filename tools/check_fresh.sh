#!/usr/bin/env bash
# Usage: tools/check_fresh.sh "what went wrong"
# Passes (with a note) if the live site was updated successfully in the last 24 hours, so a one-off problem
# does not fail the run or send an email. Fails if the site has not been updated for 24 hours.
set -u
WHAT="${1:-This run did not update the site}"
LAST=""
for id in $(gh api "repos/$GITHUB_REPOSITORY/deployments?environment=github-pages&per_page=30" --jq '.[].id'); do
  LAST=$(gh api "repos/$GITHUB_REPOSITORY/deployments/$id/statuses" --jq '[.[] | select(.state=="success")][0].created_at // empty')
  [ -n "$LAST" ] && break
done
if [ -n "$LAST" ] && [ $(( $(date +%s) - $(date -d "$LAST" +%s) )) -lt 86400 ]; then
  echo "::notice::$WHAT. The next run will try again. Last successful update of the site: $LAST."
  exit 0
fi
echo "::error::$WHAT, and the site has not been updated for 24 hours (last successful update: ${LAST:-none found})."
exit 1
