// node --test functions/test/push_audience.test.js
const test = require("node:test");
const assert = require("node:assert");
const { isDual, audienceOf, targetOf } = require("../push_audience");

const pro = { role: "professional", fcmToken: "tp" };
const dual = { role: "professional", tutor_enabled: true, fcmToken: "tp", fcmTokenTutor: "tt" };
const tutor = { role: "tutor", fcmToken: "tt" };

test("conta comum não é dual: fluxo antigo, sem audience", () => {
  assert.equal(isDual(pro), false);
  assert.equal(isDual(tutor), false);
  assert.equal(audienceOf(pro, "u", { vetId: "u" }, {}), null);
  assert.equal(audienceOf(tutor, "u", { tutorId: "u" }, {}), null);
  assert.deepEqual(targetOf(pro, null), { tokenField: "fcmToken", token: "tp", channelId: "vetvem_pro_channel_v2" });
  assert.deepEqual(targetOf(tutor, null), { tokenField: "fcmToken", token: "tt", channelId: "vetvem_channel_v2" });
});

test("tutor_enabled só vale para profissional", () => {
  assert.equal(isDual({ role: "tutor", tutor_enabled: true }), false);
  assert.equal(isDual({ role: "professional", tutor_enabled: "true" }), false);
});

test("dual: audiência pelo agendamento", () => {
  assert.equal(audienceOf(dual, "u", { vetId: "u", tutorId: "x" }, {}), "pro");
  assert.equal(audienceOf(dual, "u", { vetId: "x", tutorId: "u" }, {}), "tutor");
});

test("dual sem agendamento: respeita audience gravada, senão Pro", () => {
  assert.equal(audienceOf(dual, "u", null, { audience: "tutor" }), "tutor");
  assert.equal(audienceOf(dual, "u", null, {}), "pro");
  assert.equal(audienceOf(dual, "u", { vetId: "a", tutorId: "b" }, {}), "pro");
  assert.equal(audienceOf(dual, "u", null, { audience: "lixo" }), "pro");
});

test("dual: token e canal por app", () => {
  assert.deepEqual(targetOf(dual, "tutor"), { tokenField: "fcmTokenTutor", token: "tt", channelId: "vetvem_channel_v2" });
  assert.deepEqual(targetOf(dual, "pro"), { tokenField: "fcmToken", token: "tp", channelId: "vetvem_pro_channel_v2" });
  // sem token do Tutor ainda: não cai no token do Pro
  assert.equal(targetOf({ ...dual, fcmTokenTutor: undefined }, "tutor").token, undefined);
});
