const mongoose = require("mongoose");

const needSchema = new mongoose.Schema(
  {
    title: { type: String, required: true },
    description: { type: String, required: true },
    category: { type: String, required: true },
    isFulfilled: { type: Boolean, default: false },
    isUrgent: { type: Boolean, default: false },

    // ✅ Use only orphanageName (no orphanageId required)
    orphanageName: { type: String, required: true },

    amountReceived: { type: Number, default: 0 },
    targetAmount: { type: Number, default: 0 },

    // Donations (cash + in-kind)
    donations: [{ type: mongoose.Schema.Types.ObjectId, ref: "Donation" }],
  },
  { timestamps: true }
);

module.exports = mongoose.model("Need", needSchema);
