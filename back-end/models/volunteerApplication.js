const mongoose = require("mongoose");

const VolunteerApplicationSchema = new mongoose.Schema({
  volunteerId: { type: mongoose.Schema.Types.ObjectId, ref: "Volunteer", required: true },
  userId: { type: String, required: true },
  name: { type: String, required: true },
  skills: [String],
  availability: { type: Date, required: true },
  motivation: String,
  additionalInfo: String,
  agreedToTerms: { type: Boolean, default: false },
  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model("VolunteerApplication", VolunteerApplicationSchema);
