const express = require("express");
const router = express.Router();
const {
  createInKindDonation,
  getAllInKindDonations,
  getInKindDonationById,
  deleteInKindDonation,
} = require("../controllers/inKindDonationController");

router.post("/", createInKindDonation);
router.get("/", getAllInKindDonations);
router.get("/:id", getInKindDonationById);
router.delete("/:id", deleteInKindDonation);

module.exports = router;
