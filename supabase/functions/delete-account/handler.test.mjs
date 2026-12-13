import assert from 'node:assert/strict';
import test from 'node:test';
import {
  createDeleteAccountHandler,
  RECEIPT_TTL_MS,
  sha256Hex,
} from './handler.mjs';

const REQ_1 = '11111111-1111-4111-8111-111111111111';
const REQ_2 = '22222222-2222-4222-8222-222222222222';
const REQ_3 = '33333333-3333-4333-8333-333333333333';
const TOKEN_1 = 'a'.repeat(64);
const TOKEN_2 = 'c'.repeat(64);
const TOKEN_WRONG = 'b'.repeat(64);
const USER_A = {
  id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
  email: 'a@shop.com',
};

function makeRequest({ method = 'POST', headers = {}, body } = {}) {
  return new Request(
    'https://example.supabase.co/functions/v1/delete-account',
    {
      method,
      headers: { 'Content-Type': 'application/json', ...headers },
      body: body === undefined ? undefined : JSON.stringify(body),
    },
  );
}

function createHarness(initialTime = '2026-12-13T12:00:00.000Z') {
  let currentTimeMs = Date.parse(initialTime);
  const receipts = new Map();
  const existingUsers = new Map([[USER_A.id, USER_A]]);
  const events = [];
  let deleteCalls = 0;
  let verifyPasswordCalls = 0;
  let failBeginOnce = false;
  let failCompleteOnce = false;
  let failPrune = false;
  let ignoreExpiryInStoreLookup = false;

  const handler = createDeleteAccountHandler({
    now: () => new Date(currentTimeMs),
    async pruneExpiredConfirmations(nowIso) {
      if (failPrune) throw new Error('prune_failed');
      const nowMs = Date.parse(nowIso);
      for (const [id, row] of receipts.entries()) {
        if (Date.parse(row.expires_at) <= nowMs) {
          receipts.delete(id);
        }
      }
    },
    async findConfirmation(requestId, nowIso) {
      const row = receipts.get(requestId) ?? null;
      if (!row) return null;
      if (!ignoreExpiryInStoreLookup && Date.parse(row.expires_at) <= Date.parse(nowIso)) {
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
      events.push('beginConfirmation');
      if (failBeginOnce) {
        failBeginOnce = false;
        throw new Error('db_write_failed');
      }
      receipts.set(requestId, {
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
      events.push('completeConfirmation');
      if (failCompleteOnce) {
        failCompleteOnce = false;
        throw new Error('complete_write_failed');
      }
      const existing = receipts.get(requestId);
      assert.ok(existing, 'pending receipt must exist before completion');
      receipts.set(requestId, {
        ...existing,
        status: 'completed',
        deleted_at: deletedAt,
        expires_at: expiresAt,
        target_user_id: null,
      });
    },
    async cancelPendingConfirmation(requestId) {
      events.push('cancelPendingConfirmation');
      const existing = receipts.get(requestId);
      if (existing?.status === 'pending') {
        receipts.delete(requestId);
      }
    },
    async userExists(userId) {
      events.push('userExists');
      return existingUsers.has(userId);
    },
    async getUserByJwt(jwt) {
      if (jwt === 'valid-jwt-user-a' && existingUsers.has(USER_A.id)) {
        return USER_A;
      }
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
      events.push('deleteUser');
      deleteCalls++;
      existingUsers.delete(userId);
    },
  });

  return {
    handler,
    receipts,
    existingUsers,
    events,
    get deleteCalls() {
      return deleteCalls;
    },
    get verifyPasswordCalls() {
      return verifyPasswordCalls;
    },
    advanceMs(delta) {
      currentTimeMs += delta;
    },
    setFailBeginOnce(v) {
      failBeginOnce = v;
    },
    setFailCompleteOnce(v) {
      failCompleteOnce = v;
    },
    setFailPrune(v) {
      failPrune = v;
    },
    setIgnoreExpiryInStoreLookup(v) {
      ignoreExpiryInStoreLookup = v;
    },
  };
}

test('success path writes pending receipt BEFORE deleteUser, then marks completed without PII', async () => {
  const h = createHarness();
  const res = await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );

  assert.equal(res.status, 200);
  const body = await res.json();
  assert.equal(body.status, 'deleted');
  assert.equal(body.already_deleted, false);
  assert.equal(h.deleteCalls, 1);
  assert.equal(h.existingUsers.has(USER_A.id), false);
  assert.deepEqual(h.events, [
    'beginConfirmation',
    'deleteUser',
    'completeConfirmation',
  ]);

  const stored = h.receipts.get(REQ_1);
  assert.ok(stored);
  assert.equal(stored.status, 'completed');
  assert.equal(stored.token_hash, await sha256Hex(TOKEN_1));
  assert.equal(stored.target_user_id, null);
  assert.ok(stored.deleted_at);
  assert.equal(
    Date.parse(stored.expires_at) - Date.parse(stored.deleted_at),
    RECEIPT_TTL_MS,
  );
});

test('receipt-write failure BEFORE deleteUser aborts without deleting user and retry succeeds', async () => {
  const h = createHarness();
  h.setFailBeginOnce(true);

  const firstRes = await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );

  assert.equal(firstRes.status, 500);
  assert.deepEqual(await firstRes.json(), { error: 'receipt_write_failed' });
  assert.equal(h.deleteCalls, 0);
  assert.equal(h.existingUsers.has(USER_A.id), true);
  assert.equal(h.receipts.has(REQ_1), false);

  // Retry with the same request_id + token now succeeds.
  const retryRes = await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );

  assert.equal(retryRes.status, 200);
  assert.equal((await retryRes.json()).status, 'deleted');
  assert.equal(h.deleteCalls, 1);
  assert.equal(h.receipts.get(REQ_1)?.status, 'completed');
});

test('receipt-completion failure after deleteUser + lost response reconciles cleanly on retry', async () => {
  const h = createHarness();
  h.setFailCompleteOnce(true);

  // First call deletes the user, fails to mark receipt completed, and pretend
  // the client never received the HTTP response.
  await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_2,
        confirmation_token: TOKEN_2,
        password: 'correct-pass',
      },
    }),
  );

  assert.equal(h.deleteCalls, 1);
  assert.equal(h.existingUsers.has(USER_A.id), false);
  assert.equal(h.receipts.get(REQ_2)?.status, 'pending');

  // Client retries status with the same (request_id, token) and NO JWT.
  const statusRes = await h.handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_2,
        confirmation_token: TOKEN_2,
      },
    }),
  );

  assert.equal(statusRes.status, 200);
  const statusBody = await statusRes.json();
  assert.equal(statusBody.status, 'deleted');
  assert.equal(statusBody.already_deleted, true);
  assert.equal(h.deleteCalls, 1);
  assert.equal(h.receipts.get(REQ_2)?.status, 'completed');
  assert.equal(h.receipts.get(REQ_2)?.target_user_id, null);
});

test('lost response then retry confirms deletion without JWT or re-deleting', async () => {
  const h = createHarness();
  await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );

  const verifyBefore = h.verifyPasswordCalls;
  const retryRes = await h.handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
      },
    }),
  );

  assert.equal(retryRes.status, 200);
  const body = await retryRes.json();
  assert.equal(body.status, 'deleted');
  assert.equal(body.already_deleted, true);
  assert.equal(h.deleteCalls, 1);
  assert.equal(h.verifyPasswordCalls, verifyBefore);
});

test('retry after 24h expiry treats expired receipt as non-existent even if prune failed', async () => {
  const h = createHarness();
  await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );

  // Advance clock exactly 24h and simulate both failed pruning AND an
  // unfiltered database lookup returning the stale row.
  h.advanceMs(RECEIPT_TTL_MS);
  h.setFailPrune(true);
  h.setIgnoreExpiryInStoreLookup(true);

  const statusRes = await h.handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
      },
    }),
  );
  assert.equal(statusRes.status, 200);
  assert.deepEqual(await statusRes.json(), { status: 'not_deleted' });

  // Late delete retry without a valid session fails safely with 401.
  const lateDeleteRes = await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );
  assert.equal(lateDeleteRes.status, 401);
});

test('replay with wrong token is rejected with 403 on both status and delete', async () => {
  const h = createHarness();
  await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );

  const wrongStatusRes = await h.handler(
    makeRequest({
      body: {
        action: 'status',
        request_id: REQ_1,
        confirmation_token: TOKEN_WRONG,
      },
    }),
  );
  assert.equal(wrongStatusRes.status, 403);
  assert.deepEqual(await wrongStatusRes.json(), { error: 'forbidden' });

  const wrongDeleteRes = await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_1,
        confirmation_token: TOKEN_WRONG,
        password: 'correct-pass',
      },
    }),
  );
  assert.equal(wrongDeleteRes.status, 403);
  assert.equal(h.deleteCalls, 1);
});

test('double deletion with same request_id and token is idempotent', async () => {
  const h = createHarness();
  const firstRes = await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_3,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );
  assert.equal(firstRes.status, 200);
  assert.equal((await firstRes.json()).already_deleted, false);

  const verifyBefore = h.verifyPasswordCalls;
  const secondRes = await h.handler(
    makeRequest({
      headers: { Authorization: 'Bearer valid-jwt-user-a' },
      body: {
        action: 'delete',
        request_id: REQ_3,
        confirmation_token: TOKEN_1,
        password: 'correct-pass',
      },
    }),
  );
  assert.equal(secondRes.status, 200);
  const secondBody = await secondRes.json();
  assert.equal(secondBody.status, 'deleted');
  assert.equal(secondBody.already_deleted, true);
  assert.equal(h.deleteCalls, 1);
  assert.equal(h.verifyPasswordCalls, verifyBefore);
});
