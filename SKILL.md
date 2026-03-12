---
name: apidance-graphql
description: Query APIDance Twitter/X GraphQL endpoints with curl using an env var named API_DANCE_KEY.
metadata: {"openclaw":{"emoji":"🕺","homepage":"https://doc.apidance.pro/twitter-api-2361849f0","requires":{"bins":["bash","curl"],"env":["API_DANCE_KEY"]},"primaryEnv":"API_DANCE_KEY"}}
---

# APIDance GraphQL

Use this skill when the user wants to query APIDance Twitter/X GraphQL endpoints, search timelines, inspect tweet/user data, or check remaining APIDance quota.

## Preconditions

- The API key must be available in the environment variable `API_DANCE_KEY`.
- Use curl for network calls.
- Prefer `--get` with `--data-urlencode` for GraphQL query params such as `variables` and `features`.
- If `API_DANCE_KEY` is missing, stop and explain that the skill cannot run until the env var is set.

## What APIDance exposes

- SearchTimeline endpoint: `GET https://api.apidance.pro/graphql/SearchTimeline`
- Generic custom GraphQL endpoint: `GET https://api.apidance.pro/graphql/{id}/{path}`
- Remaining quota endpoint: `GET https://api.apidance.pro/key/{apikey}`

## HTTP Methods

- **GET** - 用于查询数据 (timeline, user, tweet 等)
- **POST** - 用于写入操作 (create tweet, favorite, retweet, bookmark 等)

## Operating rules

1. For documented endpoints such as `SearchTimeline`, call the named endpoint directly.
2. For arbitrary GraphQL operations where the user provides or the docs expose the endpoint id/path, call the generic custom endpoint.
3. Always pass the APIDance key in the request header as `apikey: $API_DANCE_KEY`.
4. Return factual summaries only. Do not invent missing fields.
5. If the API returns an error, show the error and, when possible, point to the likely bad input (`variables`, endpoint name, missing key, etc.).
6. Preserve raw JSON if the user asks for exact output.

## Recommended commands

### 1) Check quota

```bash
curl --silent --show-error --fail "https://api.apidance.pro/key/$API_DANCE_KEY"
```

### 2) Search timeline

```bash
curl --silent --show-error --fail --get 'https://api.apidance.pro/graphql/SearchTimeline' \
  --header "apikey: $API_DANCE_KEY" \
  --data-urlencode 'variables={"rawQuery":"bitcoin","count":20,"cursor":"","querySource":"typed_query","product":"Latest","includePromotedContent":false}'
```

### 2) Generic documented endpoint by name

Use this pattern when APIDance documents a direct endpoint such as `UserByScreenName`, `TweetDetail`, `UserTweets`, etc.

```bash
curl --silent --show-error --fail --get "https://api.apidance.pro/graphql/<EndpointName>" \
  --header "apikey: $API_DANCE_KEY" \
  --data-urlencode 'variables=<JSON string>'
```

If the endpoint also requires `features`, add:

```bash
--data-urlencode 'features=<JSON string>'
```

### 3) Generic custom GraphQL endpoint

Use this when the user already knows the endpoint id and path, or when the APIDance docs expose them.

```bash
curl --silent --show-error --fail --get "https://api.apidance.pro/graphql/<id>/<path>" \
  --header "apikey: $API_DANCE_KEY" \
  --data-urlencode 'variables=<JSON string>' \
  --data-urlencode 'features=<JSON string>'
```

### 4) Check remaining quota

```bash
curl --silent --show-error --fail "https://api.apidance.pro/key/$API_DANCE_KEY"
```

### 5) POST - Create a tweet

```bash
curl -X POST "https://api.apidance.pro/graphql/CreateTweet" \
  --header "apikey: $API_DANCE_KEY" \
  --header "Content-Type: application/json" \
  --data '{"variables":{"tweet_text":"Hello world","dark_request":false,"includePromotedContent":false}}'
```

### 6) POST - Favorite (like) a tweet

```bash
curl -X POST "https://api.apidance.pro/graphql/FavoriteTweet" \
  --header "apikey: $API_DANCE_KEY" \
  --header "Content-Type: application/json" \
  --data '{"variables":{"tweet_id":"1234567890"}}'
```

### 7) POST - Retweet

```bash
curl -X POST "https://api.apidance.pro/graphql/CreateRetweet" \
  --header "apikey: $API_DANCE_KEY" \
  --header "Content-Type: application/json" \
  --data '{"variables":{"tweet_id":"1234567890"}}'
```

### 8) POST - Bookmark a tweet

```bash
curl -X POST "https://api.apidance.pro/graphql/CreateBookmark" \
  --header "apikey: $API_DANCE_KEY" \
  --header "Content-Type: application/json" \
  --data '{"variables":{"tweet_id":"1234567890"}}'
```

## Preferred workflow

1. Determine whether the request is a search request, a known documented endpoint call, a custom GraphQL call, or a quota check.
2. Build the smallest valid `variables` JSON needed for the request.
3. Execute via curl.
4. Inspect the JSON response.
5. Summarize the result in clear language, including key ids, counts, timeline items, and next cursors when relevant.

## Helper script

This skill ships a curl-only helper script:

```bash
{baseDir}/scripts/apidance_graphql.sh
```

Use it instead of writing raw curl each time when that improves reliability.

### Helper script examples

```bash
# Check quota
{baseDir}/scripts/apidance_graphql.sh quota

# Search timeline
{baseDir}/scripts/apidance_graphql.sh search-timeline \
  --query 'bitcoin' \
  --product Latest \
  --count 20

# Get home timeline
{baseDir}/scripts/apidance_graphql.sh home-timeline --count 10

# Get user by screen name
{baseDir}/scripts/apidance_graphql.sh user --screen-name elonmusk

# Get tweet by ID
{baseDir}/scripts/apidance_graphql.sh tweet --id 1694634492403843248

# Get user's tweets
{baseDir}/scripts/apidance_graphql.sh user-tweets --user-id 44196397 --count 10

# Get followers
{baseDir}/scripts/apidance_graphql.sh followers --user-id 44196397 --count 20

# Get following
{baseDir}/scripts/apidance_graphql.sh following --user-id 44196397 --count 20

# Call a documented endpoint by name
{baseDir}/scripts/apidance_graphql.sh endpoint \
  --name UserByScreenName \
  --variables '{"screen_name":"OpenAI"}'

# Call a custom endpoint with id/path
{baseDir}/scripts/apidance_graphql.sh custom \
  --id iSomeGraphQlHash \
  --path SomeOperation \
  --variables '{"screen_name":"OpenAI"}' \
  --features '{"responsive_web_graphql_exclude_directive_enabled":true}'

# POST: Create a tweet
{baseDir}/scripts/apidance_graphql.sh create-tweet --text "Hello from CLI!"

# POST: Favorite a tweet
{baseDir}/scripts/apidance_graphql.sh favorite --tweet-id 1694634492403843248

# POST: Retweet
{baseDir}/scripts/apidance_graphql.sh retweet --tweet-id 1694634492403843248

# POST: Quote tweet
{baseDir}/scripts/apidance_graphql.sh quote-tweet \
  --text "My comment" \
  --attachment-url "https://x.com/user/status/1234567890"

# POST: Bookmark
{baseDir}/scripts/apidance_graphql.sh bookmark --tweet-id 1694634492403843248
```

## Output expectations

- For timeline searches: include the query, product, result count if visible, representative tweet/user hits, and any cursor for pagination.
- For tweet or user lookups: include the primary object id and the most decision-relevant fields.
- For quota checks: include remaining balance and any reset/count fields present.
- If the response body is large, summarize first and offer the raw JSON only when needed.
