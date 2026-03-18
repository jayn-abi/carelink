const Need = require("../models/need");
const InKindDonation = require("../models/inKindDonation");

// Create a new need
exports.createNeed = async (req, res) => {
  try {
    const { title, description, category, isUrgent, orphanageName, targetAmount } = req.body;

    const newNeed = new Need({
      title,
      description,
      category,
      isUrgent: isUrgent || false,
      orphanageName: orphanageName || "",
      targetAmount: targetAmount || 0,
      amountReceived: 0,
      isFulfilled: false,
      //createdBy: req.user?.id || null,
    });

    const savedNeed = await newNeed.save();
    res.status(201).json(savedNeed);
  } catch (error) {
    console.error("Error creating need:", error);
    res.status(500).json({ message: "Failed to create need" });
  }
};

// Get all needs
exports.getNeeds = async (req, res) => {
  try {
    const needs = await Need.find()
      .populate("donations")
      //.populate("createdBy", "name email");

    res.status(200).json(needs);
  } catch (error) {
    console.error("Error fetching needs:", error);
    res.status(500).json({ message: "Failed to fetch needs" });
  }
};

// Get single need by ID
exports.getNeedById = async (req, res) => {
  try {
    const need = await Need.findById(req.params.id)
      .populate("donations")
      .populate("createdBy", "name email");

    if (!need) return res.status(404).json({ message: "Need not found" });
    res.status(200).json(need);
  } catch (error) {
    console.error("Error fetching need:", error);
    res.status(500).json({ message: "Failed to fetch need" });
  }
};

// Update a need
exports.updateNeed = async (req, res) => {
  try {
    const updatedNeed = await Need.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });

    if (!updatedNeed) return res.status(404).json({ message: "Need not found" });
    res.status(200).json(updatedNeed);
  } catch (error) {
    console.error("Error updating need:", error);
    res.status(500).json({ message: "Failed to update need" });
  }
};

// Delete a need
exports.deleteNeed = async (req, res) => {
  try {
    const deletedNeed = await Need.findByIdAndDelete(req.params.id);
    if (!deletedNeed) return res.status(404).json({ message: "Need not found" });
    res.status(200).json({ message: "Need deleted successfully" });
  } catch (error) {
    console.error("Error deleting need:", error);
    res.status(500).json({ message: "Failed to delete need" });
  }
};

// Create an in-kind donation tied to a need
exports.createInKindDonation = async (req, res) => {
  try {
    const {
      needId,
      orphanageName,
      itemCategory,
      itemDescription,
      estimatedValue,
      deliveryMethod,
      donorName,
      donorEmail,
      donorPhone,
      confirmCondition,
    } = req.body;

    const donation = new InKindDonation({
      needId,
      orphanageName,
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

    const need = await Need.findById(needId);
    if (need) {
      // ✅ add donation value to amountReceived
      need.amountReceived += estimatedValue || 0;

      // ✅ update fulfillment flag
      if (need.amountReceived >= need.targetAmount && need.targetAmount > 0) {
        need.isFulfilled = true;
      } else {
        need.isFulfilled = false;
      }

      if (!need.donations.includes(donation._id)) {
        need.donations.push(donation._id);
      }

      await need.save();
    }

    res.status(201).json({ message: "In-kind donation recorded successfully", donation });
  } catch (err) {
    console.error("Error creating in-kind donation:", err);
    res.status(500).json({ message: err.message });
  }
};
