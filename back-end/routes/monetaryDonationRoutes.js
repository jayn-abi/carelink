const express = require("express");
const router = express.Router();
const multer = require("multer");
const path = require("path");
const monetaryDonationController = require("../controllers/monetaryDonationController");

// 📌 Multer storage
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, "uploads/");
  },
  filename: (req, file, cb) => {
    cb(null, Date.now() + path.extname(file.originalname));
  },
});

const upload = multer({ storage });

// 📌 Routes
router.post("/upload-receipt", upload.single("receipt"), monetaryDonationController.uploadReceiptDonation);
router.put("/:donationId/verify", monetaryDonationController.verifyDonation);

module.exports = router;
