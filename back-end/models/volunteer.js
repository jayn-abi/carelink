const mongoose = require("mongoose");

const VolunteerSchema = new mongoose.Schema({
  title: { type: String, required: true },
  description: String,
  category: { type: String, default: "General" },
  orphanageName: String,

  // ✅ use `date` instead of `startTime`
  date: { type: Date, required: true },

  // ✅ use string duration like "2 weeks"
  duration: { type: String, default: "N/A" },

  location: String,
  isOnSite: { type: Boolean, default: true },
  skills: [String],
  volunteersNeeded: { type: Number, default: 5 },

  // ❌ removed volunteersSignedUp (now joined count comes from applications)
  imageUrl: String,

  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model("Volunteer", VolunteerSchema);
