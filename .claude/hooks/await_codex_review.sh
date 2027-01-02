#!/usr/bin/env bash
# Waits for Codex to review a pull request and hands the result to Claude.
#
# As a PostToolUse hook (asyncRewake) it runs in the background after every
# Bash call, and goes on only when that call opened a pull request, marked one
# ready or asked Codex for another review. Exit code 2 wakes Claude with what
# is on stderr.
#
# By hand: await_codex_review.sh <pr-url> [commit-sha]
set -uo pipefail

readonly BOT='chatgpt-codex-connector[bot]'
readonly WAIT_SECONDS="${CODEX_REVIEW_WAIT_SECONDS:-900}"

wake() {
  printf '%s\n' "$1" >&2
  exit 2
}

output=''
if [[ $# -gt 0 ]]; then
  url="$1"
else
  input="$(cat)"
  command="$(jq -r '.tool_input.command // ""' <<<"$input")"
  # Anchored to the start of a command, so a search or a commit message that
  # mentions one of these does not count.
  grep -Eq '(^|[;&|(])[[:space:]]*gh pr (create|ready|comment)' <<<"$command" ||
    exit 0
  if ! grep -Eq 'gh pr (create|ready)' <<<"$command"; then
    grep -q '@codex review' <<<"$command" || exit 0
  fi
  output="$(jq -r '.tool_response
    | if type == "object" then "\(.stdout // "")\n\(.stderr // "")" else tostring end' <<<"$input")"
  # Already ready, or turned back into a draft: Codex will not review.
  grep -Eq 'Pull request .* is (already|converted to) "' <<<"$output" && exit 0
  # `gh pr ready` names the pull request as owner/repo#number.
  url="$(sed -E 's|.*Pull request ([^/[:space:]]+/[^#[:space:]]+)#([0-9]+) is marked.*|https://github.com/\1/pull/\2|' <<<"$output" |
    grep -Eo 'https://github\.com/[^/[:space:]]+/[^/[:space:]]+/pull/[0-9]+' | tail -1)"
fi
# No pull request in the output means the match above was only text, such as a
# line of a commit message.
[[ "$url" =~ ^https://github\.com/([^/]+/[^/]+)/pull/([0-9]+)$ ]] || exit 0
repo="${BASH_REMATCH[1]}"
number="${BASH_REMATCH[2]}"

pr="$(gh pr view "$url" --json headRefOid,isDraft 2>/dev/null)" ||
  wake "Could not read $url, so nothing is waiting for its Codex review."
# Codex skips drafts until they are marked ready.
[[ "$(jq -r .isDraft <<<"$pr")" == false ]] || exit 0
sha="${2:-$(jq -r .headRefOid <<<"$pr")}"

# When this review was asked for, by GitHub's clock. An earlier review of the
# same commit must not pass for it. Empty for a new pull request, which has no
# earlier one.
requested_at=''
if [[ "$output" =~ \#issuecomment-([0-9]+) ]]; then
  requested_at="$(gh api "repos/$repo/issues/comments/${BASH_REMATCH[1]}" -q .created_at 2>/dev/null)"
elif grep -q 'is marked as "ready for review"' <<<"$output"; then
  requested_at="$(gh api --paginate "repos/$repo/issues/$number/events" 2>/dev/null |
    jq -r '.[] | select(.event == "ready_for_review") | .created_at' | tail -1)"
fi

# Codex submits a review only when it has findings, but it always records its
# progress in a marker inside its summary comment.
review_state() {
  gh api --paginate "repos/$repo/issues/$number/comments" 2>/dev/null |
    jq -r --arg bot "$BOT" --arg since "$requested_at" '.[]
      | select(.user.login == $bot and .updated_at >= $since) | .body' |
    sed -n 's/.*<!-- codex-review-state:v1 \(.*\) -->.*/\1/p' | tail -1 |
    jq -r --arg sha "$sha" '.code_review
      | select(.commit_sha == $sha and .status == "completed")
      | if .has_any_findings then "findings" else "clean" end' 2>/dev/null
}

# One JSON object per line.
findings() {
  gh api --paginate "repos/$repo/pulls/$number/comments" 2>/dev/null |
    jq -c --arg bot "$BOT" --arg sha "$sha" --arg since "$requested_at" '.[]
      | select(.user.login == $bot and .original_commit_id == $sha and .created_at >= $since)'
}

# Shows on the pull request which findings Claude has been handed.
mark_picked_up() {
  local id
  for id in $(jq -r .id <<<"$1"); do
    gh api "repos/$repo/pulls/comments/$id/reactions" -f content=eyes >/dev/null 2>&1
  done
}

# Returns on the next review or comment, or after a minute: a clean review may
# only edit the marker, which sends no event.
wait_for_activity() {
  gh event listen --resource "$url" --timeout 1m \
    --event com.github.pull_request.review.submitted.v1,com.github.pull_request.comment.created.v1 \
    >/dev/null 2>&1
  local status=$?
  # 0 is an event, 8 the timeout. Anything else failed at once.
  [[ $status -eq 0 || $status -eq 8 ]] || sleep 15
}

deadline=$((SECONDS + WAIT_SECONDS))
while ((SECONDS < deadline)); do
  case "$(review_state)" in
    clean)
      wake "Codex reviewed $url at ${sha:0:7} and found nothing. Tell the user in one line."
      ;;
    findings)
      found="$(findings)"
      if [[ -n "$found" ]]; then
        mark_picked_up "$found"
        wake "Codex reviewed $url at ${sha:0:7} and left the findings below. Check each one against the code, reproduce it with a failing test where possible, and fix the ones that hold. Then tell the user what you fixed and what you rejected, and why. Ask before you commit, push or post on the pull request, unless the user already allowed it.

Each finding already has an 👀 reaction from this hook. Record the outcome on it as well, with +1 once its fix is pushed or -1 if you rejected it:
gh api repos/$repo/pulls/comments/<id>/reactions -f content=+1

$(jq -r '"--- \(.path):\(.line // .original_line) (id \(.id), \(.html_url))\n\(.body)\n"' <<<"$found")"
      fi
      ;;
  esac
  wait_for_activity
done

wake "Codex has not finished reviewing $url at ${sha:0:7} after $((WAIT_SECONDS / 60)) minutes. Tell the user, and do not assume the review is clean."
