#!/usr/bin/env bash
# Creates the five GitHub Environments (article steps 11.1 and 11.2):
#   dev, qa        - no protection (automatic deployment)
#   uat            - optional required reviewer (UAT_REVIEWERS=true to enable)
#   staging        - required reviewer, deployments only from the 'staging' branch
#   production     - required reviewer, deployments only from the 'main' branch
#
# Requires the GitHub CLI, signed in with permission to administer the repository:
#   gh auth login
# Run in Git Bash:  bash infra/create-github-environments.sh
set -euo pipefail

OWNER="mahedee"             # GitHub username or organization that owns the repository
REPO="enterprise-api"
REVIEWER="mahedee"     # GitHub user who approves staging/production deployments
UAT_REVIEWERS="false"            # set to "true" to require approval for uat as well

REVIEWER_ID=$(gh api "users/$REVIEWER" --jq .id)

# create_env <environment> <require reviewers: true|false> <deployment branch or empty>
create_env() {
  local env="$1" reviewers="$2" branch="$3"
  local reviewers_json="[]" policy_json="null"

  if [ "$reviewers" = "true" ]; then
    reviewers_json="[{\"type\":\"User\",\"id\":$REVIEWER_ID}]"
  fi
  if [ -n "$branch" ]; then
    policy_json='{"protected_branches":false,"custom_branch_policies":true}'
  fi

  # PUT creates the environment, or updates it if it already exists.
gh api --method PUT "repos/$OWNER/$REPO/environments/$env" --input - >/dev/null <<EOF
{
  "wait_timer": 0,
  "prevent_self_review": false,
  "reviewers": $reviewers_json,
  "deployment_branch_policy": $policy_json
}
EOF
  echo "Configured environment: $env"

  if [ -n "$branch" ]; then
    local existing
    existing=$(gh api "repos/$OWNER/$REPO/environments/$env/deployment-branch-policies" \
      --jq '.branch_policies[].name')
    if ! grep -qx "$branch" <<<"$existing"; then
      gh api --method POST "repos/$OWNER/$REPO/environments/$env/deployment-branch-policies" \
        -f name="$branch" -f type=branch >/dev/null
    fi
    echo "  deployments restricted to branch: $branch"
  fi
}

create_env dev        false ""
create_env qa         false ""
create_env uat        "$UAT_REVIEWERS" ""
create_env staging    true  "staging"
create_env production true  "main"

echo
echo "Environments in $OWNER/$REPO:"
gh api "repos/$OWNER/$REPO/environments" --jq '.environments[].name'
