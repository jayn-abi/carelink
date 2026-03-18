const Donation = require("../models/donation");
const Need = require("../models/need");

// 📌 Upload receipt donation
exports.uploadReceiptDonation = async (req, res) => {
  try {
    console.log("📥 Incoming body:", req.body);
    console.log("📎 File received:", req.file);

    const { needId, donorName, amount, paymentType, donorEmail, donorPhone, isRecurring } = req.body;

    if (!needId || !donorName || !amount || !paymentType) {
      return res.status(400).json({ error: "Missing required fields" });
    }

    if (!req.file) {
      return res.status(400).json({ error: "Receipt file is required" });
    }

    // 🔹 Get orphanageName from Need
    const need = await Need.findById(needId);
    if (!need) {
      return res.status(404).json({ error: "Need not found" });
    }

    const receiptUrl = `/uploads/${req.file.filename}`;

    const donation = new Donation({
      needId,
      orphanageName: need.orphanageName,
      donorName,
      donorEmail,
      donorPhone,
      amount,
      paymentType,
      isRecurring: isRecurring === "true",
      receiptUrl,
      donationType: "Cash",
      status: "pending",
    });

    await donation.save();

    // increment amountReceived in Need
    await Need.findByIdAndUpdate(needId, {
      $inc: { amountReceived: parseFloat(amount) },
    });

    res.status(201).json(donation);
  } catch (err) {
    console.error("❌ uploadReceiptDonation error:", err);
    res.status(500).json({ error: err.message || "Server error" });
  }
};

// 📌 Verify donation
exports.verifyDonation = async (req, res) => {
  try {
    const { donationId } = req.params;
    const donation = await Donation.findByIdAndUpdate(
      donationId,
      { status: "verified" },
      { new: true }
    );

    if (!donation) {
      return res.status(404).json({ error: "Donation not found" });
    }

    res.json(donation);
  } catch (err) {
    console.error("❌ verifyDonation error:", err);
    res.status(500).json({ error: err.message || "Server error" });
  }
};
