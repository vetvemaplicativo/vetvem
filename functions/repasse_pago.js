// Avisa o profissional SÓ quando o admin marca o repasse como pago no painel
// (payouts/{id}.status -> "paid"). O D+2 apenas gera o repasse como "due".
const admin = require("firebase-admin");
const { onDocumentUpdated } = require("firebase-functions/v2/firestore");

function becamePaid(before, after) {
  return !!after && after.status === "paid" && (before || {}).status !== "paid";
}

function paidNotification(p) {
  const valor = `R$ ${Number(p.net || 0).toFixed(2).replace(".", ",")}`;
  const pet = String(p.petName || "").replace(/^Adicionais · /, "").trim();
  const oque = p.kind === "extra" ? "aos adicionais do atendimento" : "ao atendimento";
  const dePet = pet ? ` de ${pet}` : "";
  const data = p.appointmentDate ? ` (${p.appointmentDate})` : "";
  return {
    title: "💰 Repasse enviado!",
    body: `Fizemos o PIX de ${valor} referente ${oque}${dePet}${data}.`,
    tipo: "repasse_pago",
  };
}

exports.payoutPaidNotify = onDocumentUpdated(
  { document: "payouts/{payoutId}", region: "southamerica-east1" },
  async (event) => {
    const before = event.data?.before?.data();
    const after = event.data?.after?.data();
    if (!becamePaid(before, after) || !after.vetId) return;
    // Id fixo: reentrega do evento ou remarcação não duplica o aviso.
    const ref = admin.firestore()
      .collection("notifications").doc(after.vetId)
      .collection("pending").doc(`repasse_${event.params.payoutId}`);
    try {
      await ref.create({
        ...paidNotification(after),
        read: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (e.code !== 6) throw e; // 6 = já existe
    }
  }
);

exports.__test = { becamePaid, paidNotification };
