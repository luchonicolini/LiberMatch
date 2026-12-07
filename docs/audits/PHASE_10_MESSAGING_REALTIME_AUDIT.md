# LiberMatch — Phase 10: Messaging & Realtime Audit

**Date:** 2026-12-07  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `b41164a`  
**Status:** `AUDITING` (read-only audit complete; remediation not started)

---

## 1. Executive Summary
Messaging (`messages` table, `mark_messages_read` RPC, `SupabaseConnectionsRepository`, `ConnectionsController`, `MessagingPage`, `ChatPage`) enforces strong server-side authorization: only match participants who are not blocked can `SELECT`/`INSERT` messages, `mark_messages_read` validates `auth.uid()` and `is_eligible_adult_user`, and `ConnectionsController` disposes `_messagesChannel` via `ref.onDispose`. No Critical or High security vulnerabilities were found.

---

## 2. Findings

### `MSG-01` (Medium — `PERFORMANCE / SCALABILITY`) — Unbounded `messages` query in `fetchMatches()`
- **Location:** `lib/features/connections/data/supabase_connections_repository.dart:59-64`
- **Evidence:** `.from('messages').select(...).inFilter('match_id', matchIds).order('created_at', ascending: true)` has no `LIMIT` or per-conversation pagination.
- **Impact:** As message history grows, initial Connections/Messaging load will fetch all historical messages across all matches.
- **Recommendation:** Paginate messages per conversation (e.g., latest 50 per match or on-demand in `ChatPage`).

### `MSG-02` (Low — `PERFORMANCE`) — Full `fetchMatches()` reload on Realtime `INSERT`
- **Location:** `lib/features/connections/presentation/state/connections_controller.dart:28`
- **Evidence:** `subscribeToMessages` triggers a full `fetchMatches()` reload on every Postgres `INSERT` event.
- **Recommendation:** Append the incoming message to the matching `ConnectionMatch` in-memory or fetch only the affected `match_id`.

### `MSG-03` (Informational — `NOT TESTED`) — Live Realtime & Physical-Device Chat
- **Note:** Offline widget tests (`connections_and_messaging_test.dart`, 5/5) pass; live 2-user Realtime delivery on `SM A146M` remains pending.

---

## 3. Phase 10.1 Remediation (`MSG-01` & `MSG-02`)
- **`MSG-01` (`SupabaseConnectionsRepository.fetchMatches`):** Bounded message query to `(matchIds.length * 50).clamp(50, 1000)` ordered descending and reversed per match, preventing unbounded history loads.
- **`MSG-02` (`ConnectionsController` + `subscribeToMessages`):** `subscribeToMessages` now passes `payload.newRecord` to `_applyRealtimeMessage`, which appends the new message in-memory (deduplicated by `id`, setting `hasUnread = true` only when `sender_id != currentUserId`) without triggering a full `refresh()`.
- **Verification:** `dart format --set-exit-if-changed .` (`102 files, 0 changed`), `flutter analyze` (`No issues found!`), `flutter test` (`131/131 All tests passed!`).
- **Pending:** Live 2-user Realtime delivery on `SM A146M` (`MSG-03`).

## Phase 11.1 Update (`PRIV-01`)
- `SupabaseConnectionsRepository.fetchMatches()` now fetches the latest 50 messages **per `matchId`** (`Future.wait` over `matchIds` with `.eq('match_id', matchId).order('created_at', ascending: false).limit(50)`), preventing high-volume conversations from starving less-active conversations.
