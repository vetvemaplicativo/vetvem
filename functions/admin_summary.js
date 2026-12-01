// Resumo interno ao admin (repasses) por e-mail, via Resend.
// Não usa a caixa de notificações do app: a conta do admin também é usada como
// tutor de teste e o resumo traz chaves PIX dos profissionais.
const axios = require("axios");
const { defineSecret } = require("firebase-functions/params");

const RESEND_SECRET = defineSecret("RESEND_API_KEY");
const ADMIN_EMAIL = "ronalddesouzabr@gmail.com";

function escHtml(t) {
  return String(t).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

function buildHtml(subject, lines) {
  return `<p>${escHtml(subject)}</p><ul>${lines
    .map((l) => `<li>${escHtml(l)}</li>`)
    .join("")}</ul><p style="color:#666">Resumo automático do VetVem. Registros completos na coleção payouts.</p>`;
}

async function sendAdminSummary(subject, lines) {
  await axios.post(
    "https://api.resend.com/emails",
    {
      from: "VetVem <agendamentos@mail.vetvem.com.br>",
      to: [ADMIN_EMAIL],
      subject,
      html: buildHtml(subject, lines),
    },
    { headers: { Authorization: `Bearer ${RESEND_SECRET.value()}` } }
  );
}

module.exports = { RESEND_SECRET, sendAdminSummary, buildHtml };
