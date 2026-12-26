# FEATHERED – Complete Cloudflare API Inventory

All endpoints below preserve the **exact existing Kotlin Android backend contract** without modifying URLs, HTTP methods, headers, authentication mechanisms, query parameters, request fields, or response structures.

- **Primary API Base URL**: `https://featheredsocial.site`
- **Media CDN Base URL**: `https://media.featheredsocial.site`
- **Geocoding Service**: `https://nominatim.openstreetmap.org`
- **Standard Request Headers**:
  - `Accept: application/json`
  - `Content-Type: application/json` (for JSON bodies)
  - `x-user-id: <user_id>` (when signed in)
  - `Authorization: Bearer <token>` (when session token is present)
- **Conditional Caching**: `ApiClient` supports `ETag` / `If-None-Match` and `If-Modified-Since` with `304 Not Modified` responses.
- **Rate Limiting & Errors**: `ApiActionResult` parses JSON `error` / `message` fields and honors HTTP `429` `Retry-After` headers.

---

## 1. Authentication & Users (`UserApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/users/login` | `POST` | Public | `{ email, password }` | Returns `{ token, user }`; client hydrates profile via `GET /api/users?id=`. |
| `/api/users/signup` | `POST` | Public | `{ username, email, password, nationality, location, birth_date, gender }` | Returns `{ token, user }`. |
| `/api/users/forgot-password` | `POST` | Public | `{ email }` | Sends reset email; honors `429 Retry-After`. |
| `/api/users/reset-password` | `GET` | Public | `?token=` | Validates password reset token. |
| `/api/users/reset-password` | `POST` | Public | `{ token, password, confirmPassword }` | Completes reset (`password.length >= 8`). |
| `/api/auth/user/me` | `GET` | Bearer | — | Fetches current authenticated user. |
| `/api/users` | `GET` | Optional | `?id=` or `?limit=&offset=&search=` | Single user object or list of users. |
| `/api/suggestions` | `GET` | Optional | `?user_id=&limit=&offset=` | Discover People friend suggestions. |
| `/api/users` | `PUT` | Bearer + `x-user-id` | `{ id, ...fields }` | Updates profile bio, images, location, etc. |
| `/api/user-follows` | `POST` | Bearer + `x-user-id` | `{ follower_id, following_id }` | Follows a user. |
| `/api/user-follows` | `DELETE` | Bearer + `x-user-id` | `?follower_id=&following_id=` | Unfollows a user. |
| `/api/user-follows/list` | `GET` | Optional | `?userId=` | Lists followers/following users. |

## 2. Feed & Posts (`PostsApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/feeds` | `GET` | Optional | Feed query params | Mixed social feed (posts, videos, songs, products, events, group posts). |
| `/api/posts` | `GET` | Optional | `?limit=` / filter params | Lists posts (used for fallback & reels/videos). |
| `/api/posts/by-user` | `GET` | Optional | `?userId=&...` | Lists posts authored by a specific user. |
| `/api/posts/:id` | `GET` | Optional | `?viewerId=` (fallback `/api/posts?id=&viewerId=`) | Fetches single post details. |
| `/api/posts` | `POST` | Bearer + `x-user-id` | Post payload (`video_url`/`thumb` omitted for image posts) | Creates text, image, video, or background post. |
| `/api/posts/:id` | `PATCH` | Bearer + `x-user-id` | Partial post fields | Updates existing post. |
| `/api/posts/:id` | `DELETE` | Bearer + `x-user-id` | `?user_id=` | Deletes post. |
| `/api/posts/:id` | `POST` | Optional | `{ action: "view" }` | Tracks post view impression. |
| `/api/posts/:id/report` (fallback `/api/reports`) | `POST` | Bearer + `x-user-id` | Report payload | Reports a post. |

## 3. Polymorphic Feed Interactions (`FeedInteractionApiService`)

| Action | Group | Songs | Products | Events | Posts (Default) |
| --- | --- | --- | --- | --- | --- |
| React (`POST`) | `/api/group-post-likes` | `/api/songs/:id/react` | `/api/products/:id/react` | `/api/events/:id/react` | `/api/posts/:id/react` |
| List Reactions (`GET`) | `/api/:targetType/:targetId/reactions` | same | same | same | same |
| List Comments (`GET`) | `/api/group-post-comments` | `/api/songs/:id/comments` | `/api/products/:id/reviews` | `/api/events/:id/comments` | `/api/posts/:id/comments` |
| Add Comment (`POST`) | `/api/group-post-comments` | `/api/songs/:id/comment` | `/api/products/:id/review` | `/api/events/:id/comment` | `/api/posts/:id/comments` |
| Like Comment (`POST`) | `/api/group-post-comment-likes` | `/api/song-comments/:cid/like` | `/api/product-reviews/:cid/like` | `/api/event-comments/:cid/like` | `/api/post-comments/:cid/like` |
| Delete Comment (`POST`/`DELETE`) | `/api/post-comments/:cid/delete` | `/api/songs/:id/comments` | `/api/products/:id/reviews` | `/api/post-comments/:cid/delete` | `/api/post-comments/:cid/delete` |
| Hide Comment (`POST`) | — | — | — | — | `/api/post-comments/:cid/hide` |
| Share (`POST`) | `/api/groups/posts/share` | `/api/songs/:id/share` | `/api/products/:id/share` | `/api/event/share` | `/api/posts/:id/share` |

## 4. Messaging, Presence & Call Signaling (`MessagesApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/messages/conversations` | `GET` | Bearer + `x-user-id` | — | Lists user conversations with unread counts. |
| `/api/messages/conversations/:id` | `GET` | Bearer + `x-user-id` | — | Fetches message history for conversation. |
| `/api/messages/send` | `POST` | Bearer + `x-user-id` | Message + optional attachment payload | Sends text, image, video, or voice attachment. |
| `/api/messages/mark-read` | `POST` | Bearer + `x-user-id` | Conversation/message IDs | Marks messages read. |
| `/api/messages/:id` | `PUT` | Bearer + `x-user-id` | `{ text_content }` | Edits a sent message. |
| `/api/messages/:id` | `DELETE` | Bearer + `x-user-id` | Deletion payload | Deletes a message. |
| `/api/presence/heartbeat` | `POST` | Bearer + `x-user-id` | `{}` | Sent every 45 seconds while signed in. |
| `/api/presence/status` | `GET` | Bearer + `x-user-id` | `?user_id=` | Checks online/last-seen status. |
| `/api/messages/following` | `GET` | Bearer + `x-user-id` | — | Lists followed users for starting chats. |
| `/api/calls/create` | `POST` | Bearer + `x-user-id` | Call target & type (audio/video) | Initiates call signaling session. |
| `/api/calls/signal` | `POST` | Bearer + `x-user-id` | WebRTC offer/answer/ICE/state | Exchanges call signaling messages. |
| `/api/calls/poll` | `GET` | Bearer + `x-user-id` | Call session params | Polls signaling state updates. |
| `/api/calls/incoming` | `GET` | Bearer + `x-user-id` | — | Polled every 8 seconds while signed in. |

## 5. Notifications (`NotificationsApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/notifications` | `GET` | Bearer + `x-user-id` | Filter/pagination params | Returns notification list & unread count. |
| `/api/notifications` | `PATCH` | Bearer + `x-user-id` | `{ mark_all_read: true }` or `?id=` | Marks all or single notification read. |
| `/api/notifications/:id/read` | `POST` | Bearer + `x-user-id` | `{}` | Alternate mark-read endpoint. |
| `/api/notifications` | `DELETE` | Bearer + `x-user-id` | `?id=` | Deletes notification. |
| `/api/notifications` | `POST` | Bearer + `x-user-id` | Notification payload | Creates/dispatches notification event. |

## 6. Stories (`StoriesApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/stories` | `GET` | Optional | `?viewerId=` | Active story feed. |
| `/api/stories` | `POST` | Bearer + `x-user-id` | Story payload | Creates story. |
| `/api/stories/:id` | `DELETE` | Bearer + `x-user-id` | `?user_id=` | Deletes own story. |
| `/api/stories/:id/view` | `POST` | Bearer + `x-user-id` | `{ user_id }` | Records story view. |
| `/api/stories/:id/viewers` | `GET` | Bearer + `x-user-id` | `?limit=` | Lists story viewers. |
| `/api/stories/:id/reactions` | `GET` | Optional | `?viewerId=` | Lists story reactions. |
| `/api/stories/:id/react` | `POST` | Bearer + `x-user-id` | Reaction payload | Reacts to story. |
| `/api/stories/:id/comments` | `GET` / `POST` | Optional / Bearer | `?viewerId=` / comment body | Reads or creates story comments. |
| `/api/stories/comments/:cid/like` | `POST` | Bearer + `x-user-id` | `{ user_id }` | Likes a story comment. |
| `/api/stories/:id/reply` | `POST` | Bearer + `x-user-id` | Reply payload | Sends DM reply to story author. |
| `/api/stories/:id/share` | `POST` | Bearer + `x-user-id` | `{ user_id }` | Shares story. |
| `/api/stories/:id/report` | `POST` | Bearer + `x-user-id` | Report payload | Reports story. |
| `/api/stories/:id/analytics` | `GET` | Bearer + `x-user-id` | — | Returns story analytics. |

## 7. Groups (`GroupsApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/groups` | `GET` / `POST` | Optional / Bearer | `?viewerId=` / group payload | Lists or creates groups. |
| `/api/group-suggestions` | `GET` | Optional | Suggestion params | Suggested groups. |
| `/api/group-members` | `POST` / `DELETE` | Bearer + `x-user-id` | Member params | Joins or leaves group. |
| `/api/groups/:id/join` | `POST` | Bearer + `x-user-id` | `{ user_id }` | Joins specific group. |
| `/api/group-posts` | `GET` / `POST` | Optional / Bearer | Group post params/body | Lists or creates group/job posts. |
| `/api/group-posts` | `PUT` | Bearer + `x-user-id` | `?post_id=` + all 12 job fields | **Preserves Kotlin contract** — must resend all 12 job fields. |
| `/api/group-posts` | `DELETE` | Bearer + `x-user-id` | Delete query params | Deletes group post. |
| `/api/group-invites` | `GET` / `POST` | Bearer + `x-user-id` | `?user_id=` / invite payload | Lists or sends/responds to group invites. |

## 8. Marketplace / MarketPoint (`MarketplaceApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/products` | `GET` / `POST` | Optional / Bearer | Filter params / listing body | Lists or creates MarketPoint products. |
| `/api/products` | `PATCH` | Bearer + `x-user-id` | `?id=` (strips `id`, `media_url`, `media_urls`) | **Preserves Kotlin contract**. |
| `/api/products` | `DELETE` | Bearer + `x-user-id` | Delete query params | Deletes listing. |
| `/api/products/:id/react` | `POST` | Bearer + `x-user-id` | Reaction payload | Reacts to listing. |
| `https://nominatim.openstreetmap.org/search` | `GET` | Public | Query string | Location autocomplete for MarketPoint listings. |

## 9. Events (`EventsApiService`)

| Endpoint | Method | Auth | Params / Body | Response & Notes |
| --- | --- | --- | --- | --- |
| `/api/events` | `GET` / `POST` | Optional / Bearer | Filter params / event body | Lists or creates events. |
| `/api/events/:id` | `PATCH` | Bearer + `x-user-id` | Event fields | Updates event. |
| `/api/events/:id` | `DELETE` | Bearer + `x-user-id` | `?user_id=` | Deletes event. |
| `/api/events/:id/:action` | `POST` | Bearer + `x-user-id` | `{ user_id }` | RSVP (`interested`, `going`, etc.). |

## 10. Ads Manager, Analytics, Backgrounds & F-Music

| Service | Endpoint | Method | Notes |
| --- | --- | --- | --- |
| `AdsApiService` | `/api/ads/feeds` (fallback `/api/ads/feed`) | `GET` | Sponsored feed ads. |
| `AdsApiService` | `/api/ads/my` | `GET` | User's ad campaigns. |
| `AdsApiService` | `/api/ads/push` | `POST` | Creates/promotes ad campaign. |
| `AdsApiService` | `/api/ads/pause` | `POST` | `{ ad_id, id, paused }` |
| `AdsApiService` | `/api/ads/delete` | `POST` | `{ ad_id, id }` |
| `AnalyticsApiService` | `/api/analytics/overview` | `GET` | `?period=` (creator/account analytics). |
| `BackgroundsApiService` | `/api/backgrounds/animated` | `GET` | Lists animated/reality post backgrounds. |
| `BackgroundsApiService` | `/api/backgrounds/animated/:id` | `GET` | `?_t=` fetches background definition. |
| `SongsApiService` | `/api/songs` | `GET` / `POST` / `DELETE` | F-Music catalog, upload, and delete. |

## 11. Media Upload, Link Preview & Push Devices

| Service | Endpoint | Method | Auth | Notes |
| --- | --- | --- | --- | --- |
| `MediaUploadService` | `/api/upload` | `POST` (multipart) | Bearer + `x-user-id` | Uploads 3-variant images (`thumb` 320px/72%, `feed` 1080px/82%, `orig` 1600px/86%), avatars (720px/86%), covers (1920px/88%), videos (`posts/videos/720p`), audio, and chat attachments to `media.featheredsocial.site`. |
| `LinkPreviewService` | `/api/link-preview` | `GET` | Public | `?url=` fetches OpenGraph title, image, description. |
| `FcmService` | `/api/devices` | `POST` | Bearer + `x-user-id` | Registers FCM push token + `stable_device_id` (Firebase is used **solely** for FCM push delivery). |
