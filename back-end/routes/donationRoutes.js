const express = require("express");
const router = express.Router();
const { createCashDonation } = require("../controllers/donationController");

// Cash donations
router.post("/cash", createCashDonation);

module.exports = router;
