const test = require("node:test");
const assert = require("node:assert/strict");
const P = require("../lembrete_pendente_lib");

const at = (s) => new Date(`${s}:00-03:00`).getTime();
// pedido pago às 11:28 de 16/12 para as 17:00 do mesmo dia (caso real: urgente, prazo 3h)
const appt = (over = {}) => ({
  status: "pending_confirmation", paymentStatus: "approved", date: "16/12/2026", time: "17:00",
  paymentUpdatedAt: new Date(at("2026-12-16T11:28")), vetName: "Vivian", tutorName: "Ana Souza", ...over,
});

test("só pedido pago e pendente recebe lembrete", () => {
  const now = at("2026-12-16T12:00");
  assert.equal(P.pendingReminderDue(appt({ status: "confirmed" }), now), null);
  assert.equal(P.pendingReminderDue(appt({ paymentStatus: "pending_payment" }), now), null);
  assert.equal(P.pendingReminderDue(appt({ proposalStatus: "awaiting_tutor" }), now), null);
  assert.equal(P.pendingReminderDue(appt({ relocationStatus: "awaiting_tutor" }), now), null);
});

test("consulta breve: a cada 30 min, contando do aviso inicial", () => {
  assert.equal(P.pendingReminderDue(appt(), at("2026-12-16T11:57")), null);
  const d = P.pendingReminderDue(appt(), at("2026-12-16T11:58"));
  assert.equal(d.n, 1); assert.equal(d.urgent, true);
  const a2 = appt({ pendingReminders: { count: 1, lastAtMs: at("2026-12-16T11:58") } });
  assert.equal(P.pendingReminderDue(a2, at("2026-12-16T12:20")), null);
  assert.equal(P.pendingReminderDue(a2, at("2026-12-16T12:28")).n, 2);
});

test("consulta breve: no máximo 5; e não incomoda perto do fim do prazo", () => {
  const a = appt({ pendingReminders: { count: 5, lastAtMs: at("2026-12-16T12:00") } });
  assert.equal(P.pendingReminderDue(a, at("2026-12-16T13:00")), null);
  // prazo termina 14:28; faltando 5 min não avisa
  const b = appt({ pendingReminders: { count: 2, lastAtMs: at("2026-12-16T13:00") } });
  assert.equal(P.pendingReminderDue(b, at("2026-12-16T14:23")), null);
});

test("consulta mais longe: a cada 1h, máximo 3, e nunca de madrugada", () => {
  const far = (over = {}) => appt({ date: "20/12/2026", ...over });
  assert.equal(P.pendingReminderDue(far(), at("2026-12-16T12:20")), null);
  const d = P.pendingReminderDue(far(), at("2026-12-16T12:28"));
  assert.equal(d.n, 1); assert.equal(d.urgent, false);
  assert.equal(P.pendingReminderDue(far({ pendingReminders: { count: 3, lastAtMs: 0 } }), at("2026-12-16T14:00")), null);
  // pago às 21:30, prazo 00:30: 22:30 é madrugada para consulta não urgente
  const late = far({ paymentUpdatedAt: new Date(at("2026-12-16T21:30")) });
  assert.equal(P.pendingReminderDue(late, at("2026-12-16T22:31")), null);
});

test("consulta que já começou não recebe lembrete", () => {
  assert.equal(P.pendingReminderDue(appt(), at("2026-12-16T17:01")), null);
});

test("texto do lembrete cita o prazo restante", () => {
  const m = P.buildMessage(appt(), "Rex", 87);
  assert.match(m.body, /Rex \(tutor Ana\)/);
  assert.match(m.body, /1h25/);
});
