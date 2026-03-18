const mongoose = require("mongoose");

const inKindDonationSchema = new mongoose.Schema({
  orphanageName: { type: String, required: true }, // ✅ matches cash donations
  needId: { type: mongoose.Schema.Types.ObjectId, ref: "Need", required: true },
  itemCategory: { type: String, required: true },
  itemDescription: { type: String, required: true },
  estimatedValue: { type: Number, default: 0 },
  deliveryMethod: { type: String, required: true },
  donorName: { type: String, required: true },
  donorEmail: { type: String, required: true },
  donorPhone: { type: String, required: true },
  confirmCondition: { type: Boolean, required: true },
  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model("InKindDonation", inKindDonationSchema);
