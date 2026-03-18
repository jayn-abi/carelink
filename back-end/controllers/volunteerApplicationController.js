const VolunteerApplication = require("../models/volunteerApplication");

// Apply for a volunteer
exports.applyForVolunteer = async (req, res) => {
  try {
    const { volunteerId } = req.params;
    const { userId, name, skills, availability, motivation, additionalInfo, agreedToTerms } = req.body;

    const application = new VolunteerApplication({
      volunteerId,
      userId,
      name,
      skills,
      availability,
      motivation,
      additionalInfo,
      agreedToTerms,
    });

    await application.save();

    res.status(201).json({ success: true, data: application });
  } catch (err) {
    console.error("❌ Error applying for volunteer:", err);
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get applications for one volunteer
exports.getApplicationsByVolunteer = async (req, res) => {
  try {
    const { volunteerId } = req.params;
    const applications = await VolunteerApplication.find({ volunteerId });
    res.json({ success: true, data: applications });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get applications for one user
exports.getApplicationsByUser = async (req, res) => {
  try {
    const { userId } = req.params;
    const applications = await VolunteerApplication.find({ userId });
    res.json({ success: true, data: applications });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
