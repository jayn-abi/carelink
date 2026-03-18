require("dotenv").config();
const mongoose = require("mongoose");
const Volunteer = require("./models/volunteer");

const MONGO_URI = process.env.MONGO_URI || "mongodb://127.0.0.1:27017/orphanageDB";

const seedVolunteers = async () => {
  try {
    await mongoose.connect(MONGO_URI);
    console.log("✅ Connected to MongoDB");

    // Clear existing (optional, you already did manually)
    await Volunteer.deleteMany({});
    console.log("🗑️ Cleared old volunteers");

    const volunteers = [
      {
        title: "Teach Basic English to Children",
        orphanageName: "St. Mary Orphanage",
        description: "Help children improve their English reading and writing skills.",
        category: "Education",
        date: new Date("2025-10-30"),
        duration: "2 weeks",
        location: "Manila",
        skills: ["Teaching", "English", "Patience"],
        volunteersNeeded: 10,
      },
      {
        title: "Medical Check-up for Kids",
        orphanageName: "Good Samaritan Orphanage",
        description: "Assist doctors and nurses in conducting health check-ups.",
        category: "Healthcare",
        date: new Date("2025-11-05"),
        duration: "1 day",
        location: "Quezon City",
        skills: ["Nursing", "Medical Aid"],
        volunteersNeeded: 5,
      },
      {
        title: "Weekend Sports Coaching",
        orphanageName: "Hope Foundation",
        description: "Coach children in basketball and teamwork.",
        category: "Sports",
        date: new Date("2025-11-10"),
        duration: "3 days",
        location: "Cebu City",
        skills: ["Basketball", "Coaching", "Leadership"],
        volunteersNeeded: 8,
      },
    ];

    await Volunteer.insertMany(volunteers);
    console.log("🌱 Seeded volunteers successfully!");
    process.exit();
  } catch (err) {
    console.error("❌ Error seeding volunteers:", err);
    process.exit(1);
  }
};

seedVolunteers();
