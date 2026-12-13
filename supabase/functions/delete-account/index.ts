import { createClient } from 'jsr:@supabase/supabase-js@2';
import { createDeleteAccountHandler } from './handler.mjs';

const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';

const adminClient = createClient(supabaseUrl, serviceRoleKey, {
  auth: {
    persistSession: false,
    autoRefreshToken: false,
  },
});

const handler = createDeleteAccountHandler({
  async pruneExpiredConfirmations(nowIso: string) {
    await adminClient
      .from('deleted_account_confirmations')
      .delete()
      .lte('expires_at', nowIso);
  },

  async findConfirmation(requestId: string, nowIso: string) {
    const { data, error } = await adminClient
      .from('deleted_account_confirmations')
      .select(
        'request_id, token_hash, status, target_user_id, created_at, deleted_at, expires_at',
      )
      .eq('request_id', requestId)
      .gt('expires_at', nowIso)
      .maybeSingle();
    if (error) throw error;
    return data;
  },

  async beginConfirmation({
    requestId,
    tokenHash,
    targetUserId,
    createdAt,
    expiresAt,
  }: {
    requestId: string;
    tokenHash: string;
    targetUserId: string;
    createdAt: string;
    expiresAt: string;
  }) {
    const { error } = await adminClient
      .from('deleted_account_confirmations')
      .insert({
        request_id: requestId,
        token_hash: tokenHash,
        status: 'pending',
        target_user_id: targetUserId,
        created_at: createdAt,
        deleted_at: null,
        expires_at: expiresAt,
      });
    if (error) throw error;
  },

  async completeConfirmation({
    requestId,
    deletedAt,
    expiresAt,
  }: {
    requestId: string;
    deletedAt: string;
    expiresAt: string;
  }) {
    const { error } = await adminClient
      .from('deleted_account_confirmations')
      .update({
        status: 'completed',
        deleted_at: deletedAt,
        expires_at: expiresAt,
        target_user_id: null,
      })
      .eq('request_id', requestId);
    if (error) throw error;
  },

  async cancelPendingConfirmation(requestId: string) {
    await adminClient
      .from('deleted_account_confirmations')
      .delete()
      .eq('request_id', requestId)
      .eq('status', 'pending');
  },

  async userExists(userId: string) {
    const { data, error } = await adminClient.auth.admin.getUserById(userId);
    if (!error && data?.user) return true;
    const code = (error as { code?: string; status?: number } | null)?.code;
    const status = (error as { code?: string; status?: number } | null)?.status;
    if (status === 404 || code === 'user_not_found') {
      return false;
    }
    throw error ?? new Error('Unable to verify user existence');
  },

  async getUserByJwt(jwt: string) {
    const { data, error } = await adminClient.auth.getUser(jwt);
    if (error || !data?.user) return null;
    return {
      id: data.user.id,
      email: data.user.email ?? '',
    };
  },

  async verifyPassword({
    expectedUserId,
    email,
    password,
  }: {
    expectedUserId: string;
    email: string;
    password: string;
  }) {
    const verifyClient = createClient(supabaseUrl, supabaseAnonKey, {
      auth: {
        persistSession: false,
        autoRefreshToken: false,
      },
    });
    const { data, error } = await verifyClient.auth.signInWithPassword({
      email,
      password,
    });
    if (error) {
      const code = (error as { code?: string; status?: number }).code;
      const status = (error as { status?: number }).status;
      if (
        code === 'invalid_credentials' ||
        status === 400 ||
        status === 401
      ) {
        return false;
      }
      throw error;
    }
    const verified = data?.user?.id === expectedUserId;
    if (data?.session) {
      await verifyClient.auth.signOut({ scope: 'local' }).catch(() => {});
    }
    return verified;
  },

  async deleteUser(userId: string) {
    // Hard delete (shouldSoftDelete = false) so auth.users deletion cascades
    // through cloud backup tables and prevents stale JWTs from writing again.
    const { error } = await adminClient.auth.admin.deleteUser(userId, false);
    if (error) throw error;
  },
});

Deno.serve(handler);
