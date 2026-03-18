const InKindDonation = require("../models/inKindDonation");
const Need = require("../models/need");

const createInKindDonation = async (req, res) => {
  try {
    const {
      needId,
      itemCategory,
      itemDescription,
      estimatedValue,
      deliveryMethod,
      donorName,
      donorEmail,
      donorPhone,
      confirmCondition,
    } = req.body;

    if (
      !needId ||
      !itemCategory ||
      !itemDescription ||
      estimatedValue == null ||
      !deliveryMethod ||
      !donorName ||
      !donorEmail ||
      !donorPhone ||
      confirmCondition == null
    ) {
      return res.status(400).json({ message: "All fields are required" });
    }

    const need = await Need.findById(needId);
    if (!need) {
      return res.status(404).json({ message: "Need not found" });
    }

    const donation = new InKindDonation({
      needId,
      orphanageName: need.orphanageName, // ✅ use orphanageName, not ID
      itemCategory,
      itemDescription,
      estimatedValue,
      deliveryMethod,
      donorName,
      donorEmail,
      donorPhone,
      confirmCondition,
    });

    await donation.save();

    if (estimatedValue) {
      need.amountReceived += estimatedValue;
    }

    if (!need.donations.includes(donation._id)) {
      need.donations.push(donation._id);
    }

    if (need.amountReceived >= need.targetAmount && need.targetAmount > 0) {
      need.isFulfilled = true;
    }

    await need.save();

    res.status(201).json({
      message: "In-kind donation recorded successfully",
      donation,
    });
  } catch (error) {
    console.error("Error creating in-kind donation:", error);
    res.status(500).json({ message: "Server error while creating donation" });
  }
};

const getAllInKindDonations = async (req, res) => {
  try {
    const donations = await InKindDonation.find();
    res.status(200).json(donations);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error fetching donations" });
  }
};

const getInKindDonationById = async (req, res) => {
  try {
    const donation = await InKindDonation.findById(req.params.id);
    if (!donation) return res.status(404).json({ message: "Donation not found" });
    res.json(donation);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error fetching donation" });
  }
};

const deleteInKindDonation = async (req, res) => {
  try {
    const donation = await InKindDonation.findByIdAndDelete(req.params.id);
    if (!donation) return res.status(404).json({ message: "Donation not found" });
    res.json({ message: "Donation deleted successfully" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error deleting donation" });
  }
};

module.exports = {
  createInKindDonation,
  getAllInKindDonations,
  getInKindDonationById,
  deleteInKindDonation,
};
