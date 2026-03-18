const express = require("express");
const router = express.Router();
const proceedsReportController = require("../controllers/proceedsReportController");

router.get("/", proceedsReportController.getReport);

module.exports = router;
