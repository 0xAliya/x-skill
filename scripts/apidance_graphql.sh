#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://api.apidance.pro"

require_key() {
  if [[ -z "${API_DANCE_KEY:-}" ]]; then
    echo "Error: env var 'API_DANCE_KEY' is required." >&2
    exit 1
  fi
}

api_get() {
  local url="$1"
  shift || true
  curl --silent --show-error --fail --get "$url" \
    --header "apikey: $API_DANCE_KEY" \
    "$@"
}

api_post() {
  local url="$1"
  local data="$2"
  shift 2 || true
  curl --silent --show-error --fail -X POST "$url" \
    --header "apikey: $API_DANCE_KEY" \
    --header "Content-Type: application/json" \
    --data "$data" \
    "$@"
}

usage() {
  cat <<'USAGE'
Usage:
  # Quota check
  apidance_graphql.sh quota

  # Search timeline
  apidance_graphql.sh search-timeline --query <text> [--product Latest] [--count 20] [--cursor ""]

  # Common GET endpoints
  apidance_graphql.sh home-timeline [--count 20]
  apidance_graphql.sh user --screen-name <username>
  apidance_graphql.sh user-by-id --user-id <id>
  apidance_graphql.sh tweet --id <tweet-id>
  apidance_graphql.sh user-tweets --user-id <id> [--count 20]
  apidance_graphql.sh user-tweets --screen-name <username> [--count 20]
  apidance_graphql.sh followers --user-id <id> [--count 20]
  apidance_graphql.sh following --user-id <id> [--count 20]

  # Generic GET endpoint
  apidance_graphql.sh endpoint --name <EndpointName> --variables '<json>' [--features '<json>']
  apidance_graphql.sh custom --id <id> --path <path> --variables '<json>' [--features '<json>']

  # POST endpoints (write operations)
  apidance_graphql.sh create-tweet --text <tweet-text>
  apidance_graphql.sh favorite --tweet-id <id>
  apidance_graphql.sh retweet --tweet-id <id>
  apidance_graphql.sh quote-tweet --text <text> --attachment-url <url>
  apidance_graphql.sh bookmark --tweet-id <id>

Examples:
  # Check quota
  apidance_graphql.sh quota

  # Search
  apidance_graphql.sh search-timeline --query 'bitcoin' --product Latest --count 20

  # Get home timeline
  apidance_graphql.sh home-timeline --count 10

  # Get user info
  apidance_graphql.sh user --screen-name elonmusk

  # Get tweet
  apidance_graphql.sh tweet --id 1694634492403843248

  # Get user's tweets
  apidance_graphql.sh user-tweets --user-id 44196397 --count 10

  # Followers/Following
  apidance_graphql.sh followers --user-id 44196397 --count 20

  # Post a tweet
  apidance_graphql.sh create-tweet --text "Hello from CLI!"

  # Like a tweet
  apidance_graphql.sh favorite --tweet-id 1694634492403843248

  # Retweet
  apidance_graphql.sh retweet --tweet-id 1694634492403843248

  # Quote tweet
  apidance_graphql.sh quote-tweet --text "My comment" --attachment-url "https://x.com/user/status/123"
USAGE
}

cmd_quota() {
  require_key
  curl --silent --show-error --fail "$BASE_URL/key/$API_DANCE_KEY"
}

cmd_endpoint() {
  require_key
  local name=""
  local variables=""
  local features=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --name) name="$2"; shift 2 ;;
      --variables) variables="$2"; shift 2 ;;
      --features) features="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$name" ]] || { echo "Error: --name is required" >&2; exit 1; }
  [[ -n "$variables" ]] || { echo "Error: --variables is required" >&2; exit 1; }

  if [[ -n "$features" ]]; then
    api_get "$BASE_URL/graphql/$name" \
      --data-urlencode "variables=$variables" \
      --data-urlencode "features=$features"
  else
    api_get "$BASE_URL/graphql/$name" \
      --data-urlencode "variables=$variables"
  fi
}

cmd_custom() {
  require_key
  local id=""
  local path=""
  local variables=""
  local features=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --id) id="$2"; shift 2 ;;
      --path) path="$2"; shift 2 ;;
      --variables) variables="$2"; shift 2 ;;
      --features) features="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$id" ]] || { echo "Error: --id is required" >&2; exit 1; }
  [[ -n "$path" ]] || { echo "Error: --path is required" >&2; exit 1; }
  [[ -n "$variables" ]] || { echo "Error: --variables is required" >&2; exit 1; }

  if [[ -n "$features" ]]; then
    api_get "$BASE_URL/graphql/$id/$path" \
      --data-urlencode "variables=$variables" \
      --data-urlencode "features=$features"
  else
    api_get "$BASE_URL/graphql/$id/$path" \
      --data-urlencode "variables=$variables"
  fi
}

cmd_search_timeline() {
  require_key
  local query=""
  local product="Latest"
  local count="20"
  local cursor=""
  local query_source="typed_query"
  local include_promoted="false"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --query) query="$2"; shift 2 ;;
      --product) product="$2"; shift 2 ;;
      --count) count="$2"; shift 2 ;;
      --cursor) cursor="$2"; shift 2 ;;
      --query-source) query_source="$2"; shift 2 ;;
      --include-promoted) include_promoted="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$query" ]] || { echo "Error: --query is required" >&2; exit 1; }

  local variables
  variables=$(printf '{"rawQuery":"%s","count":%s,"cursor":"%s","querySource":"%s","product":"%s","includePromotedContent":%s}' \
    "$query" "$count" "$cursor" "$query_source" "$product" "$include_promoted")

  api_get "$BASE_URL/graphql/SearchTimeline" \
    --data-urlencode "variables=$variables"
}

# Common GET endpoint shortcuts
cmd_home_timeline() {
  require_key
  local count="20"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --count) count="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  local variables
  variables=$(printf '{"count":%s,"includePromotedContent":false,"latestControlAvailable":true,"requestContext":"launch"}' "$count")

  api_get "$BASE_URL/graphql/HomeLatestTimeline" \
    --data-urlencode "variables=$variables"
}

cmd_user() {
  require_key
  local screen_name=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --screen-name) screen_name="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$screen_name" ]] || { echo "Error: --screen-name is required" >&2; exit 1; }

  local variables
  variables=$(printf '{"screen_name":"%s","withSafetyModeUserFields":true,"withHighlightedLabel":true}' "$screen_name")

  api_get "$BASE_URL/graphql/UserByScreenName" \
    --data-urlencode "variables=$variables"
}

cmd_user_by_id() {
  require_key
  local user_id=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --user-id) user_id="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$user_id" ]] || { echo "Error: --user-id is required" >&2; exit 1; }

  local variables
  variables=$(printf '{"userId":"%s","withHighlightedLabel":false}' "$user_id")

  api_get "$BASE_URL/graphql/UserByRestId" \
    --data-urlencode "variables=$variables"
}

cmd_tweet() {
  require_key
  local tweet_id=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --id) tweet_id="$2"; shift 2 ;;
      --tweet-id) tweet_id="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$tweet_id" ]] || { echo "Error: --id or --tweet-id is required" >&2; exit 1; }

  local variables
  variables=$(printf '{"tweetId":"%s","withHighlightedLabel":true,"withTweetQuoteCount":true,"includePromotedContent":true,"withBirdwatchPivots":true,"withVoice":true,"withReactions":true}' "$tweet_id")

  api_get "$BASE_URL/graphql/TweetResultByRestId" \
    --data-urlencode "variables=$variables"
}

cmd_user_tweets() {
  require_key
  local user_id=""
  local screen_name=""
  local count="20"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --user-id) user_id="$2"; shift 2 ;;
      --screen-name) screen_name="$2"; shift 2 ;;
      --count) count="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  local variables
  if [[ -n "$user_id" ]]; then
    variables=$(printf '{"userId":"%s","count":%s,"includePromotedContent":false,"withQuickPromoteEligibilityTweetFields":true,"withVoice":true,"withV2Timeline":true}' "$user_id" "$count")
  elif [[ -n "$screen_name" ]]; then
    # First resolve screen name to user id, then fetch tweets
    local user_data
    user_data=$(api_get "$BASE_URL/graphql/UserByScreenName" \
      --data-urlencode "variables={\"screen_name\":\"$screen_name\"}")
    user_id=$(echo "$user_data" | grep -o '"rest_id":"[^"]*"' | head -1 | cut -d'"' -f4)
    if [[ -z "$user_id" ]]; then
      echo "Error: Could not resolve screen name to user id" >&2
      exit 1
    fi
    variables=$(printf '{"userId":"%s","count":%s,"includePromotedContent":false,"withQuickPromoteEligibilityTweetFields":true,"withVoice":true,"withV2Timeline":true}' "$user_id" "$count")
  else
    echo "Error: --user-id or --screen-name is required" >&2
    exit 1
  fi

  api_get "$BASE_URL/graphql/UserTweets" \
    --data-urlencode "variables=$variables"
}

cmd_followers() {
  require_key
  local user_id=""
  local count="20"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --user-id) user_id="$2"; shift 2 ;;
      --count) count="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$user_id" ]] || { echo "Error: --user-id is required" >&2; exit 1; }

  local variables
  variables=$(printf '{"userId":"%s","count":%s,"includePromotedContent":false}' "$user_id" "$count")

  api_get "$BASE_URL/graphql/Followers" \
    --data-urlencode "variables=$variables"
}

cmd_following() {
  require_key
  local user_id=""
  local count="20"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --user-id) user_id="$2"; shift 2 ;;
      --count) count="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$user_id" ]] || { echo "Error: --user-id is required" >&2; exit 1; }

  local variables
  variables=$(printf '{"userId":"%s","count":%s,"includePromotedContent":false}' "$user_id" "$count")

  api_get "$BASE_URL/graphql/Following" \
    --data-urlencode "variables=$variables"
}

# POST endpoint commands
cmd_create_tweet() {
  require_key
  local tweet_text=""
  local dark_request="false"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --text) tweet_text="$2"; shift 2 ;;
      --dark-request) dark_request="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$tweet_text" ]] || { echo "Error: --text is required" >&2; exit 1; }

  local data
  data=$(printf '{"tweet_text":"%s","dark_request":%s,"includePromotedContent":false}' "$tweet_text" "$dark_request")

  api_post "$BASE_URL/graphql/CreateTweet" "{\"variables\":$data}"
}

cmd_favorite() {
  require_key
  local tweet_id=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --tweet-id) tweet_id="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$tweet_id" ]] || { echo "Error: --tweet-id is required" >&2; exit 1; }

  local data
  data=$(printf '{"tweet_id":"%s"}' "$tweet_id")

  api_post "$BASE_URL/graphql/FavoriteTweet" "{\"variables\":$data}"
}

cmd_retweet() {
  require_key
  local tweet_id=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --tweet-id) tweet_id="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$tweet_id" ]] || { echo "Error: --tweet-id is required" >&2; exit 1; }

  local data
  data=$(printf '{"tweet_id":"%s"}' "$tweet_id")

  api_post "$BASE_URL/graphql/CreateRetweet" "{\"variables\":$data}"
}

cmd_quote_tweet() {
  require_key
  local tweet_text=""
  local attachment_url=""
  local dark_request="false"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --text) tweet_text="$2"; shift 2 ;;
      --attachment-url) attachment_url="$2"; shift 2 ;;
      --dark-request) dark_request="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$tweet_text" ]] || { echo "Error: --text is required" >&2; exit 1; }
  [[ -n "$attachment_url" ]] || { echo "Error: --attachment-url is required" >&2; exit 1; }

  local data
  data=$(printf '{"tweet_text":"%s","attachment_url":"%s","dark_request":%s,"includePromotedContent":false}' "$tweet_text" "$attachment_url" "$dark_request")

  api_post "$BASE_URL/graphql/CreateTweet" "{\"variables\":$data}"
}

cmd_bookmark() {
  require_key
  local tweet_id=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --tweet-id) tweet_id="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
  done

  [[ -n "$tweet_id" ]] || { echo "Error: --tweet-id is required" >&2; exit 1; }

  local data
  data=$(printf '{"tweet_id":"%s"}' "$tweet_id")

  api_post "$BASE_URL/graphql/CreateBookmark" "{\"variables\":$data}"
}

main() {
  local cmd="${1:-}"
  if [[ $# -gt 0 ]]; then shift; fi

  case "$cmd" in
    # Quota
    quota) cmd_quota "$@" ;;

    # Search
    search-timeline) cmd_search_timeline "$@" ;;

    # Common GET endpoints
    home-timeline) cmd_home_timeline "$@" ;;
    user) cmd_user "$@" ;;
    user-by-id) cmd_user_by_id "$@" ;;
    tweet) cmd_tweet "$@" ;;
    user-tweets) cmd_user_tweets "$@" ;;
    followers) cmd_followers "$@" ;;
    following) cmd_following "$@" ;;

    # Generic
    endpoint) cmd_endpoint "$@" ;;
    custom) cmd_custom "$@" ;;

    # POST endpoints
    create-tweet) cmd_create_tweet "$@" ;;
    favorite) cmd_favorite "$@" ;;
    retweet) cmd_retweet "$@" ;;
    quote-tweet) cmd_quote_tweet "$@" ;;
    bookmark) cmd_bookmark "$@" ;;

    -h|--help|"") usage ;;
    *) echo "Unknown command: $cmd" >&2; usage; exit 1 ;;
  esac
}

main "$@"
