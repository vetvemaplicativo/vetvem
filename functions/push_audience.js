// Profissional que também usa o app do Tutor (conta única, papel "professional"
// + tutor_enabled). Cada notificação precisa ir só ao app certo: token e canal
// separados, e a caixa de cada app filtra pelo campo `audience`.
//
// Contas comuns (só tutor ou só profissional) NÃO passam por aqui: retorna null
// e o fluxo antigo (fcmToken, sem audience) continua idêntico.

const TUTOR_TOKEN_FIELD = "fcmTokenTutor";

function isDual(user) {
  return !!user && user.role === "professional" && user.tutor_enabled === true;
}

// 'pro' | 'tutor' | null (conta comum). `appt` é o agendamento citado na
// notificação (ou null). Sem pista, cai no Pro (o app que o profissional já tinha).
function audienceOf(user, uid, appt, data) {
  if (!isDual(user)) return null;
  if (appt) {
    if (appt.vetId === uid) return "pro";
    if (appt.tutorId === uid) return "tutor";
  }
  if (data && (data.audience === "pro" || data.audience === "tutor")) return data.audience;
  return "pro";
}

// Campo do token e canal Android para o destinatário.
function targetOf(user, audience) {
  if (audience === "tutor") {
    return { tokenField: TUTOR_TOKEN_FIELD, token: user[TUTOR_TOKEN_FIELD], channelId: "vetvem_channel_v2" };
  }
  const pro = user.role === "professional";
  return {
    tokenField: "fcmToken",
    token: user.fcmToken,
    channelId: pro ? "vetvem_pro_channel_v2" : "vetvem_channel_v2",
  };
}

module.exports = { TUTOR_TOKEN_FIELD, isDual, audienceOf, targetOf };
