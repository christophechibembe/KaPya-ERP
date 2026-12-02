// API simulée pour l'écran de connexion : aucun appel réseau, aucun mot de passe conservé.
let calls = 0;

export async function signIn(email) {
  calls += 1;
  window.__signInCalls = calls;
  window.__lastEmail = email;
  if (window.__slowLogin) await new Promise(resolve => setTimeout(resolve, 300));
  if (window.__failLogin) throw new Error('Invalid login credentials');
  if (window.__networkLogin) throw new TypeError('Failed to fetch');
}

export const mfaStatus = async () => ({ needs: false });
export const signUp = async () => ({ confirm: true });
export const signOut = () => {};
export const db = { rpc: async () => ({}) };
export const sendPasswordReset = async () => {};
export const setNewPassword = async () => {};
export const mfaVerify = async () => {};
