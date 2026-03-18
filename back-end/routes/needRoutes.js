const express = require("express");
const router = express.Router();
const {
  createNeed,
  getNeeds,
  getNeedById,
  updateNeed,
  deleteNeed,
  createInKindDonation,
} = require("../controllers/needController");

// CRUD for Needs
router.post("/", createNeed);
router.get("/", getNeeds);
router.get("/:id", getNeedById);
router.put("/:id", updateNeed);
router.delete("/:id", deleteNeed);

// In-kind donation for a need
router.post("/in-kind-donations", createInKindDonation);

module.exports = router;
