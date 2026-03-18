const express = require("express");
const router = express.Router();
const { getAllOrphanages } = require("../controllers/orphanageController");

// GET /api/orphanages
router.get("/", getAllOrphanages);

module.exports = router;
