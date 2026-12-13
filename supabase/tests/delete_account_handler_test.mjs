import assert from 'node:assert/strict';
import {
  createDeleteAccountHandler,
  RECEIPT_TTL_MS,
  sha256Hex,
} from '../functions/delete-account/handler.mjs';

const REQ_1 = '11111111-1111-4111-8111-111111111111';
const REQ_2 = '22222222-2222-4222-8222-222222222222';
const TOKEN_1 = 'a'.repeat(64);
const TOKEN_WRONG = 'b'.repeat(64);
const USER_A = { id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', email: 'a@shop.com' };

function makeRequest({ method = 'POST', headers = {}, body } = {}) {
  return new Request('https://example.supabase.co/functions/v1/delete-account', {
    method,
    headers: { 'Content-Type': 'application/json', ...headers },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
}

async function run() {
  const confirmations = new Map();
  const existingUsers = new Set([USER_A.id]);
  const deletedUsers = [];
  let verifyPasswordCalls = 0;
  let currentTimeMs = Date.parse('2026-12-07T12:00:00.000Z');

  const handler = createDeleteAccountHandler({
    now: () => new Date(currentTimeMs),
    async pruneExpiredConfirmations(nowIso) {
      const nowMs = Date.parse(nowIso);
      for (const [id, row] of confirmations.entries()) {
        if (Date.parse(row.expires_at) <= nowMs) {
          confirmations.delete(id);
        }
      }
    },
    async findConfirmation(requestId, nowIso) {
      const row = confirmations.get(requestId);
      if (!row || Date.parse(row.expires_at) <= Date.parse(nowIso)) {
        return null;
      }
      return { ...row };
    },
    async beginConfirmation({
      requestId,
      tokenHash,
      targetUserId,
      createdAt,
      expiresAt,
    }) {
      confirmations.set(requestId, {
        request_id: requestId,
        token_hash: tokenHash,
        status: 'pending',
        target_user_id: targetUserId,
        created_at: createdAt,
        deleted_at: null,
        expires_at: expiresAt,
      });
    },
    async completeConfirmation({ requestId, deletedAt, expiresAt }) {
      const row = confirmations.get(requestId);
      assert.ok(row);
      confirmations.set(requestId, {
        ...row,
        status: 'completed',
        deleted_at: deletedAt,
        expires_at: expiresAt,
        target_user_id: null,
      });
    },
    async cancelPendingConfirmation(requestId) {
      const row = confirmations.get(requestId);
      if (row?.status === 'pending') confirmations.delete(requestId);
    },
    async userExists(userId) {
      return existingUsers.has(userId);
    },
    async getUserByJwt(jwt) {
      if (jwt === 'valid-jwt-user-a' && existingUsers.has(USER_A.id)) return USER_A;
      return null;
    },
    async verifyPassword({ expectedUserId, email, password }) {
      verifyPasswordCalls++;
      return (
        expectedUserId === USER_A.id &&
        email === USER_A.email &&
        password === 'correct-pass'
      );
    },
    async deleteUser(userId) {
      deletedUsers.push(userId);
      existingUsers.delete(userId);
    },
  });

  // 1. Rejects non-POST methods.
  const getRes = await handler(makeRequest({ method: 'GET' }));
  assert.equal(getRes.status, 405);

  // 2. Rejects invalid request_id or short confirmation_token.
  const badReqRes = await handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: { request_id: 'not-a-uuid', confirmation_token: 'short', password: 'x' },
    }),
  );
  assert.equal(badReqRes.status, 400);

  // 3. Rejects missing or invalid JWT without calling deleteUser.
  const unauthRes = await handler(
    makeRequest({
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );
  assert.equal(unauthRes.status, 401);
  assert.equal(deletedUsers.length, 0);

  // 4. Rejects wrong password without calling deleteUser.
  const badPassRes = await handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'wrong-password',
      },
    }),
  );
  assert.equal(badPassRes.status, 403);
  assert.deepEqual(await badPassRes.json(), { error: 'invalid_password' });
  assert.equal(deletedUsers.length, 0);

  // 5. Status check before deletion reports not_deleted.
  const statusBeforeRes = await handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
      },
    }),
  );
  assert.equal(statusBeforeRes.status, 200);
  assert.deepEqual(await statusBeforeRes.json(), { status: 'not_deleted' });

  // 6. Successful deletion derives target user strictly from verified JWT
  //    (ignoring spoofed user_id/email in body) and records only hashed token.
  const deleteRes = await handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
        user_id: '99999999-9999-4999-8999-999999999999',
        email: 'victim@shop.com',
      },
    }),
  );
  assert.equal(deleteRes.status, 200);
  const deleteBody = await deleteRes.json();
  assert.equal(deleteBody.status, 'deleted');
  assert.equal(deleteBody.already_deleted, false);
  assert.deepEqual(deletedUsers, [USER_A.id]);

  const storedConfirmation = confirmations.get(REQ_1);
  assert.ok(storedConfirmation);
  assert.equal(storedConfirmation.status, 'completed');
  assert.equal(storedConfirmation.token_hash, await sha256Hex(TOKEN_1));
  assert.equal(storedConfirmation.target_user_id, null);
  assert.equal(Object.hasOwn(storedConfirmation, 'email'), false);

  // 7. Lost-response recovery succeeds with matching request_id + token even
  //    without a valid JWT and does NOT invoke deleteUser again.
  const verifyCallsBeforeRetry = verifyPasswordCalls;
  const retryStatusRes = await handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
      },
    }),
  );
  assert.equal(retryStatusRes.status, 200);
  const retryStatusBody = await retryStatusRes.json();
  assert.equal(retryStatusBody.status, 'deleted');
  assert.equal(retryStatusBody.already_deleted, true);
  assert.equal(deletedUsers.length, 1);
  assert.equal(verifyPasswordCalls, verifyCallsBeforeRetry);

  // 8. Wrong confirmation_token for an existing request_id is rejected (403).
  const wrongTokenRes = await handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_1,
        confirmation_token: TOKEN_WRONG,
      },
    }),
  );
  assert.equal(wrongTokenRes.status, 403);

  // 9. Unknown request_id status check still reports not_deleted.
  const unknownStatusRes = await handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_2,
        confirmation_token: TOKEN_1,
      },
    }),
  );
  assert.equal(unknownStatusRes.status, 200);
  assert.deepEqual(await unknownStatusRes.json(), { status: 'not_deleted' });

  // 10. Expired confirmation (> 24h) is treated as non-existent on every read.
  currentTimeMs += RECEIPT_TTL_MS;
  const expiredRes = await handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
      },
    }),
  );
  assert.equal(expiredRes.status, 200);
  assert.deepEqual(await expiredRes.json(), { status: 'not_deleted' });

  console.log('ALL_DELETE_ACCOUNT_HANDLER_TESTS_PASSED');
}

run().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
