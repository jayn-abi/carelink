const express = require("express");
const router = express.Router();
const volunteerController = require("../controllers/volunteerController");

// Create new volunteer
router.post("/", volunteerController.createVolunteer);

// Get all volunteers (with volunteersJoined count)
router.get("/", volunteerController.getVolunteers);

module.exports = router;
