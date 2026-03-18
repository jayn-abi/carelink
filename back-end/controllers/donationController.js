const Donation = require("../models/donation");
const Need = require("../models/need");

// Create Cash Donation
const createCashDonation = async (req, res) => {
  try {
    const { needId, orphanageName, donorName, amount } = req.body;

    if (!needId || !orphanageName || !donorName || !amount) {
      return res.status(400).json({ message: "All fields are required" });
    }

    const donation = new Donation({
      needId,
      orphanageName,
      donorName,
      donationType: "Cash",
      amount,
      status: "succeeded", // Or "pending" if handled by PayMongo webhook
    });

    await donation.save();

    // Update Need's amountReceived
    const need = await Need.findById(needId);
    if (need) {
      need.amountReceived += amount;

      if (need.amountReceived >= need.targetAmount && need.targetAmount > 0) {
        need.isFulfilled = true;
      }

      await need.save();
    }

    res.status(201).json({
      message: "Cash donation recorded successfully",
      donation,
    });
  } catch (err) {
    console.error("Error creating cash donation:", err);
    res.status(500).json({ message: err.message });
  }
};

module.exports = {
  createCashDonation,
};
