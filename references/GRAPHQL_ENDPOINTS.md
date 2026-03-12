# APIDance GraphQL endpoint catalog

This file mirrors the `twitter-api > graphql` section documented on APIDance and records the documented route, HTTP method, and a sample payload extracted from the docs.

## POST endpoints

### CreateTweet
- Method: `POST`
- Route: `/graphql/CreateTweet`
- Doc: `https://doc.apidance.pro/createtweet-11278521e0`
- Sample variables:
```json
{"tweet_text":"hello","dark_request":false,"reply":{"in_reply_to_tweet_id":"123","exclude_reply_user_ids":[]},"media":{"media_entities":[{"media_id":"1869610428579606520","tagged_users":[]}],"possibly_sensitive":false},"semantic_annotation_ids":[],"includePromotedContent":false}
```

### CreateNoteTweet
- Method: `POST`
- Route: `/graphql/CreateNoteTweet`
- Doc: `https://doc.apidance.pro/createnotetweet-11450706e0`
- Sample variables:
```json
{"tweet_text":"hello","dark_request":false,"media":{"media_entities":[],"possibly_sensitive":false},"semantic_annotation_ids":[],"includePromotedContent":false}
```

### CreateRetweet
- Method: `POST`
- Route: `/graphql/CreateRetweet`
- Doc: `https://doc.apidance.pro/createretweet-11278890e0`
- Sample variables:
```json
{"tweet_id":"123"}
```

### QuoteTweet
- Method: `POST`
- Display name: `QuoteTweet`
- Documented route: `/graphql/CreateTweet`
- Doc: `https://doc.apidance.pro/quotetweet-11279525e0`
- Sample variables:
```json
{"tweet_text":"fight!","attachment_url":"https://x.com/realDonaldTrump/status/1852944751370109241","dark_request":false,"media":{"media_entities":[],"possibly_sensitive":false},"semantic_annotation_ids":[],"includePromotedContent":false}
```

### FavoriteTweet
- Method: `POST`
- Route: `/graphql/FavoriteTweet`
- Doc: `https://doc.apidance.pro/favoritetweet-11278892e0`
- Sample variables:
```json
{"tweet_id":"123"}
```

### CreateBookmark
- Method: `POST`
- Route: `/graphql/CreateBookmark`
- Doc: `https://doc.apidance.pro/createbookmark-11279575e0`
- Sample raw body:
```json
{"tweet_id":"1852944751370109241"}
```

## GET endpoints

### HomeLatestTimeline
- Route: `/graphql/HomeLatestTimeline`
- Sample variables:
```json
{"count":20,"includePromotedContent":false,"latestControlAvailable":true,"requestContext":"launch"}
```

### SearchTimeline
- Route: `/graphql/SearchTimeline`
- Sample variables:
```json
{"rawQuery":"twitter","count":40,"cursor":"","querySource":"typed_query","product":"Latest","includePromotedContent":false}
```
- Documented products: `Top`, `Latest`, `People`, `Photos`, `Videos`

### AudioSpaceSearch
- Route: `/graphql/AudioSpaceSearch`
- Sample variables:
```json
{"filter":"Upcoming","query":"a"}
```

### AudioSpaceById
- Route: `/graphql/AudioSpaceById`
- Sample variables:
```json
{"id":"1YpJkglaMaYJj","isMetatagsQuery":false,"withReplays":true,"withListeners":true}
```

### TweetDetail
- Route: `/graphql/TweetDetail`
- Sample variables:
```json
{"focalTweetId":"1694634492403843248","referrer":"profile","controller_data":"DAACDAABDAABCgABAAAAAAAAAAAKAAkAAAABFPY0+AAAAAA=","with_rux_injections":false,"includePromotedContent":false,"withCommunity":true,"withQuickPromoteEligibilityTweetFields":true,"withBirdwatchNotes":true,"withVoice":true,"withV2Timeline":true}
```

### TweetResultByRestId
- Route: `/graphql/TweetResultByRestId`
- Sample variables:
```json
{"tweetId":"1694513603251241143","withHighlightedLabel":true,"withTweetQuoteCount":true,"includePromotedContent":true,"withBirdwatchPivots":true,"withVoice":true,"withReactions":true}
```

### UserByScreenName
- Route: `/graphql/UserByScreenName`
- Sample variables:
```json
{"screen_name":"elonmusk","withSafetyModeUserFields":true,"withHighlightedLabel":true}
```

### UserByRestId
- Route: `/graphql/UserByRestId`
- Sample variables:
```json
{"userId":"44196397","withHighlightedLabel":false}
```

### UserTweets
- Route: `/graphql/UserTweets`
- Sample variables:
```json
{"userId":"44196397","count":20,"includePromotedContent":false,"withQuickPromoteEligibilityTweetFields":true,"withVoice":true,"withV2Timeline":true}
```

### UserTweetsAndReplies
- Route: `/graphql/UserTweetsAndReplies`
- Sample variables:
```json
{"userId":"44196397","count":20,"includePromotedContent":false,"withCommunity":true,"withVoice":true,"withV2Timeline":true}
```

### UserMedia
- Route: `/graphql/UserMedia`
- Sample variables:
```json
{"userId":"44196397","count":20,"includePromotedContent":false,"withClientEventToken":false,"withBirdwatchNotes":false,"withVoice":true,"withV2Timeline":true}
```

### Followers
- Route: `/graphql/Followers`
- Sample variables:
```json
{"userId":"44196397","count":20,"includePromotedContent":false}
```

### Following
- Route: `/graphql/Following`
- Sample variables:
```json
{"userId":"44196397","count":20,"includePromotedContent":false}
```

### FollowersYouKnow
- Route: `/graphql/FollowersYouKnow`
- Sample variables:
```json
{"userId":"44196397","count":20,"includePromotedContent":false}
```
- Note: the docs sample also includes an `AuthToken` header.

### Retweeters
- Route: `/graphql/Retweeters`
- Sample variables:
```json
{"tweetId":"1694634492403843248","count":20,"includePromotedContent":false}
```

### ListLatestTweetsTimeline
- Route: `/graphql/ListLatestTweetsTimeline`
- Sample variables:
```json
{"listId":"123","count":20,"includePromotedContent":false}
```

### ProfileSpotlightsQuery
- Route: `/graphql/ProfileSpotlightsQuery`
- Sample variables:
```json
{"screen_name":"elonmusk"}
```

### CommunitiesFetchOneQuery
- Route: `/graphql/CommunitiesFetchOneQuery`
- Sample variables:
```json
{"communityId":"1517189118140325888","withDmMuting":false}
```

### CommunityMembers
- Display name: `CommunityMembers`
- Documented route: `/graphql/membersSliceTimeline_Query`
- Sample variables:
```json
{"communityId":"1517189118140325888","cursor":null}
```

### CommunityTweetsTimeline
- Route: `/graphql/CommunityTweetsTimeline`
- Sample variables:
```json
{"communityId":"1517189118140325888","count":20,"displayLocation":"Community","rankingMode":"Relevance","withCommunity":true}
```

### BlueVerifiedFollowers
- Route: `/graphql/BlueVerifiedFollowers`
- Sample variables:
```json
{"userId":"44196397","count":20,"includePromotedContent":false}
```

### AiTrendByRestId
- Route: `/graphql/AiTrendByRestId`
- Sample variables:
```json
{"trendId":"1983681844601069653","includePromotedContent":false,"withBirdwatchNotes":false,"withVoice":false,"withCommunity":false}
```

### TrendRelevantUsers
- Route: `/graphql/TrendRelevantUsers`
- Sample variables:
```json
{"trendId":"1983681844601069653"}
```
