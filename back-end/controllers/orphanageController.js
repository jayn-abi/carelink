const OrphanagePost = require("../models/orphanagePost");
const Need = require("../models/need");
const InKindDonation = require("../models/inKindDonation");

// Get distinct orphanages across Posts, Needs, and InKind Donations
const getAllOrphanages = async (req, res) => {
  try {
    const fromPosts = await OrphanagePost.distinct("orphanageName");
    const fromNeeds = await Need.distinct("orphanageName");
    const fromInKind = await InKindDonation.distinct("orphanageName");

    // merge + deduplicate
    const allOrphanages = [...new Set([...fromPosts, ...fromNeeds, ...fromInKind])];

    res.json(allOrphanages);
  } catch (err) {
    console.error("Error fetching orphanages:", err);
    res.status(500).json({ message: "Failed to fetch orphanages" });
  }
};

module.exports = { getAllOrphanages };
