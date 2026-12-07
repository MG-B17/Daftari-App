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
      .lt('expires_at', nowIso);
  },

  async findConfirmation(requestId: string) {
    const { data, error } = await adminClient
      .from('deleted_account_confirmations')
      .select('request_id, token_hash, deleted_at')
      .eq('request_id', requestId)
      .maybeSingle();
    if (error) throw error;
    return data;
  },

  async recordConfirmation({
    requestId,
    tokenHash,
    deletedAt,
  }: {
    requestId: string;
    tokenHash: string;
    deletedAt: string;
  }) {
    const expiresAt = new Date(
      Date.parse(deletedAt) + 24 * 60 * 60 * 1000,
    ).toISOString();
    const { error } = await adminClient
      .from('deleted_account_confirmations')
      .upsert(
        {
          request_id: requestId,
          token_hash: tokenHash,
          deleted_at: deletedAt,
          expires_at: expiresAt,
        },
        { onConflict: 'request_id' },
      );
    if (error) throw error;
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
