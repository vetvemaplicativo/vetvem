// node --test functions/test/repasse_pago.test.js
const test = require("node:test");
const assert = require("node:assert");
const { becamePaid, paidNotification } = require("../repasse_pago").__test;

test("só avisa na passagem para pago", () => {
  assert.equal(becamePaid({ status: "due" }, { status: "paid" }), true);
  assert.equal(becamePaid({ status: "paid" }, { status: "paid" }), false);
  assert.equal(becamePaid({ status: "due" }, { status: "due" }), false);
});

test("texto da consulta e dos adicionais", () => {
  assert.equal(
    paidNotification({ net: 212.5, petName: "Rex", appointmentDate: "08/12/2026" }).body,
    "Fizemos o PIX de R$ 212,50 referente ao atendimento de Rex (08/12/2026).");
  assert.equal(
    paidNotification({ net: 40, kind: "extra", petName: "Adicionais · Mia" }).body,
    "Fizemos o PIX de R$ 40,00 referente aos adicionais do atendimento de Mia.");
});
