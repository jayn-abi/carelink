const Donation = require("../models/donation");
const Need = require("../models/need");

// Handle PayMongo webhook events
exports.handlePayMongoWebhook = async (req, res) => {
  try {
    const event = req.body;

    if (!event || !event.data) {
      return res.status(400).json({ error: "Invalid webhook payload" });
    }

    const data = event.data;
    const paymentStatus = data.attributes?.status;
    const paymentId = data.id;

    console.log("Webhook received:", paymentId, paymentStatus);

    // Find donation linked to this payment intent/source
    const donation = await Donation.findOne({ paymongoPaymentIntentId: paymentId });

    if (!donation) {
      console.warn("Donation not found for PayMongo ID:", paymentId);
      return res.status(200).json({ message: "Donation not found" });
    }

    // ✅ Payment succeeded → update donation + related Need
    if (paymentStatus === "succeeded" || paymentStatus === "paid") {
      donation.status = "succeeded";
      await donation.save();

      const need = await Need.findById(donation.needId);
      if (need) {
        need.amountReceived += donation.amount;
        if (need.amountReceived >= need.targetAmount && need.targetAmount > 0) {
          need.isFulfilled = true;
        }
        await need.save();
      }
    }

    // ❌ Payment failed/canceled → mark donation failed
    if (paymentStatus === "failed" || paymentStatus === "cancelled") {
      donation.status = "failed";
      await donation.save();
    }

    res.status(200).json({ message: "Webhook processed" });
  } catch (err) {
    console.error("Webhook error:", err);
    res.status(500).json({ error: err.message });
  }
};
