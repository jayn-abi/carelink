const Donation = require("../models/donation");       // Monetary
const InKindDonation = require("../models/inKindDonation"); 
const Need = require("../models/need");


exports.getReport = async (req, res) => {
  try {
    const { month, orphanageId } = req.query;

    // Parse month (yyyy-MM)
    const start = new Date(`${month}-01`);
    const end = new Date(start);
    end.setMonth(end.getMonth() + 1);

    // --- Filters ---
    const donationFilter = { createdAt: { $gte: start, $lt: end } };
    const inKindFilter = { createdAt: { $gte: start, $lt: end } };

    if (orphanageId && orphanageId !== "all") {
      donationFilter.orphanageId = orphanageId;
      inKindFilter.orphanageId = orphanageId;
    }

    // --- Fetch donations ---
    const donations = await Donation.find(donationFilter); // Monetary
    const inKindDonations = await InKindDonation.find(inKindFilter); // In-Kind

    // --- Summary ---
    const totalMonetary = donations.reduce((sum, d) => sum + (d.amount || 0), 0);
    const totalInKind = inKindDonations.reduce(
      (sum, d) => sum + (d.estimatedValue || 0),
      0
    );

    const donorCount = new Set([
      ...donations.map((d) => d.donorName),
      ...inKindDonations.map((d) => d.donorName),
    ]).size;

    const needs = await Need.find();
    const needsTotal = needs.length;
    const needsFulfilled = needs.filter(
      (n) => n.amountReceived >= n.targetAmount
    ).length;

    // Count in-kind items
    const inKindItemsCount = inKindDonations.length;

    // --- Breakdown by need ---
    const donationBreakdown = needs.map((n) => {
      // Safely sum in-kind donations linked to this need
      const inKindForNeed = inKindDonations
        .filter((d) => d.needId && d.needId.toString() === n._id.toString())
        .reduce((sum, d) => sum + (d.estimatedValue || 0), 0);

      return {
        label: n.title,
        amount: n.amountReceived + inKindForNeed,
        max: n.targetAmount,
      };
    });

    res.json({
      monthlySummary: {
        totalDonations: totalMonetary + totalInKind, 
        donorCount,
        needsFulfilled,
        needsTotal,
        inKindItemsCount,
      },
      donationBreakdown,
    });
  } catch (err) {
    console.error(" getReport error:", err);
    res.status(500).json({ error: err.message || "Server Error" });
  }
};
