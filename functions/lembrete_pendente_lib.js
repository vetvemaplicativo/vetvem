// Lembretes ao profissional enquanto um pedido PAGO espera resposta (pending_confirmation).
// Regras puras (sem Firestore), testadas em test/lembrete_pendente.test.js.
//   Consulta breve (faltam <= 24h quando foi paga): lembrete a cada 30 min, no máximo 5.
//   Consulta mais longe: a cada 60 min, no máximo 3.
//   Nunca de madrugada (22h-7h) nas consultas mais longes; as breves não esperam.
// O 1º aviso ("Novo agendamento pago!") sai no pagamento e conta como o ponto de partida.
// A rotina (lembretes.js) grava appointments/{id}.pendingReminders = { count, lastAtMs }.
const { parseApptDateTime } = require("./lembretes_lib");
const { responseWindowMinutes, formatWindow } = require("./realocacao_lib");

const MIN = 60e3;
const HOUR = 3600e3;
const URGENT_WITHIN_MS = 24 * HOUR;
const URGENT_EVERY_MIN = 30;
const NORMAL_EVERY_MIN = 60;
const URGENT_MAX = 5;
const NORMAL_MAX = 3;
const MIN_LEFT_MIN = 10; // não incomoda quando o prazo acaba em menos disso

const brtHour = (nowMs) => new Date(nowMs - 3 * HOUR).getUTCHours();
const toMs = (v) => (v && typeof v.toMillis === "function" ? v.toMillis() : v instanceof Date ? v.getTime() : Number(v) || null);

// Quando o prazo do profissional termina (ms) e quando começou a contar. `appt` pode trazer
// paymentUpdatedAt/createdAt como Timestamp do Firestore ou Date.
function deadlineInfo(appt) {
  const paidMs = toMs(appt.paymentUpdatedAt) || toMs(appt.createdAt);
  if (!paidMs) return null;
  const end = appt.responseDeadline
    ? Number(appt.responseDeadline)
    : paidMs + responseWindowMinutes(appt, paidMs) * MIN;
  return { paidMs, end };
}

const isUrgent = (apptMs, paidMs) => apptMs !== null && apptMs - paidMs <= URGENT_WITHIN_MS;

// Devolve { n, urgent, leftMin } se um lembrete deve sair agora; senão null.
function pendingReminderDue(appt, nowMs) {
  if (!appt || appt.status !== "pending_confirmation" || appt.paymentStatus !== "approved") return null;
  if (appt.proposalStatus === "awaiting_tutor" || appt.relocationStatus === "awaiting_tutor") return null;
  const dl = deadlineInfo(appt);
  if (!dl) return null;
  const at = parseApptDateTime(appt.date, appt.time);
  const apptMs = at ? at.getTime() : null;
  if (apptMs !== null && apptMs <= nowMs) return null;
  const leftMin = Math.floor((dl.end - nowMs) / MIN);
  if (leftMin < MIN_LEFT_MIN) return null;

  const urgent = isUrgent(apptMs, dl.paidMs);
  const prev = appt.pendingReminders || {};
  const count = Number(prev.count) || 0;
  if (count >= (urgent ? URGENT_MAX : NORMAL_MAX)) return null;
  const hour = brtHour(nowMs);
  if (!urgent && (hour < 7 || hour >= 22)) return null;
  // O 1º lembrete conta a partir do aviso inicial (pagamento); os seguintes, do último lembrete.
  const last = Number(prev.lastAtMs) || dl.paidMs;
  const every = (urgent ? URGENT_EVERY_MIN : NORMAL_EVERY_MIN) * MIN;
  if (nowMs - last < every) return null;
  return { n: count + 1, urgent, leftMin };
}

const firstName = (s) => String(s || "").trim().split(/\s+/)[0] || "";

function buildMessage(appt, pet, leftMin) {
  const tutor = firstName(appt.tutorName);
  const left = formatWindow(Math.max(5, leftMin - (leftMin % 5)));
  return {
    title: "⏳ Pedido aguardando sua resposta",
    body: `${pet}${tutor ? ` (tutor ${tutor})` : ""}, ${appt.date || ""} às ${appt.time || ""}. ` +
      `Aceite ou recuse em até ${left}; depois o pedido é cancelado e o valor volta ao tutor.`,
  };
}

module.exports = { pendingReminderDue, buildMessage, deadlineInfo, URGENT_MAX, NORMAL_MAX, URGENT_EVERY_MIN, NORMAL_EVERY_MIN };
