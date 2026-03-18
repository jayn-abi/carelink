const express = require("express");
const router = express.Router();
const volunteerApplicationController = require("../controllers/volunteerApplicationController");

// Apply for a volunteer opportunity
router.post("/:volunteerId/apply", volunteerApplicationController.applyForVolunteer);

// Get all applications for a specific volunteer
router.get("/:volunteerId", volunteerApplicationController.getApplicationsByVolunteer);

// (Optional) Get all applications by a specific user
router.get("/user/:userId", volunteerApplicationController.getApplicationsByUser);

module.exports = router;
