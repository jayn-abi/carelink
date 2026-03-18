const Volunteer = require("../models/volunteer");
const VolunteerApplication = require("../models/volunteerApplication");

// Create new volunteer opportunity
exports.createVolunteer = async (req, res) => {
  try {
    const volunteer = new Volunteer(req.body);
    await volunteer.save();
    res.status(201).json({ success: true, data: volunteer });
  } catch (err) {
    console.error("❌ Error creating volunteer:", err);
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get all volunteers (with joined count derived from applications)
exports.getVolunteers = async (req, res) => {
  try {
    const { category } = req.query;
    const filter = {};
    if (category && category !== "All") filter.category = category;

    // fetch volunteers
    const volunteers = await Volunteer.find(filter).sort({ date: 1 });

    // fetch all applications once
    const applications = await VolunteerApplication.find();

    // attach joined count dynamically
    const enriched = volunteers.map((v) => {
      const joined = applications.filter(
        (a) => a.volunteerId.toString() === v._id.toString()
      ).length;

      return {
        ...v.toObject(),
        volunteersJoined: joined, // ✅ always accurate
      };
    });

    res.json({ success: true, data: enriched });
  } catch (err) {
    console.error("❌ Error fetching volunteers:", err);
    res.status(500).json({ success: false, message: err.message });
  }
};
