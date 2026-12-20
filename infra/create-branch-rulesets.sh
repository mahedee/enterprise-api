OWNER="mahedee"
REPO="enterprise-api"

declare -A REVIEWS=([dev]=1 [qa]=1 [uat]=1 [staging]=2 [main]=2)

for BRANCH in dev qa uat staging main; do
gh api --method POST "repos/$OWNER/$REPO/rulesets" --input - <<EOF
{
  "name": "protect-$BRANCH",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": { "include": ["refs/heads/$BRANCH"], "exclude": [] }
  },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": ${REVIEWS[$BRANCH]},
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    }
  ]
}
EOF
done