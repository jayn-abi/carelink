require("dotenv").config();
const express = require("express");
const cors = require("cors");
const connectDB = require("./config/db");

const app = express();

// Connect to MongoDB
connectDB();

// Middleware
app.use(express.json()); // must come before routes
app.use(express.urlencoded({ extended: true }));

// CORS configuration
const corsOptions = {
  origin: "*",
  credentials: true,
  allowedHeaders: ["Content-Type", "Authorization", "X-Requested-With"],
  methods: ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
};
app.use(cors(corsOptions));

// 📌 Serve uploaded receipts (publicly accessible for verification)
app.use("/uploads", express.static("uploads"));

// --- Route imports ---
const userRoutes = require("./routes/userRoutes");
const articleRoutes = require("./routes/articleRoutes");
const needRoutes = require("./routes/needRoutes");
const volunteerRoutes = require("./routes/volunteerRoutes");
const orphanagePostRoutes = require("./routes/orphanagePostRoutes");
const donationRoutes = require("./routes/donationRoutes"); // in-kind + cash (legacy)
const volunteerApplicationRoutes = require("./routes/volunteerApplicationRoutes");
const inKindDonationRoutes = require("./routes/inKindDonationRoutes");
const monetaryDonationRoutes = require("./routes/monetaryDonationRoutes");
const proceedsReportRoutes = require("./routes/proceedsReportRoutes");

// --- API Routes ---
app.use("/api/users", userRoutes);
app.use("/api/articles", articleRoutes);
app.use("/api/needs", needRoutes);
app.use("/api/volunteers", volunteerRoutes);
app.use("/api/orphanagePosts", orphanagePostRoutes);
app.use("/api/donations", donationRoutes); // if still used elsewhere
app.use("/api/volunteer-applications", volunteerApplicationRoutes);
app.use("/api/in-kind-donations", inKindDonationRoutes);
app.use("/api/monetary-donations", monetaryDonationRoutes);
app.use("/api/proceeds-report", proceedsReportRoutes);

// --- Global error handler ---
app.use((err, req, res, next) => {
  console.error("❌ Error:", err.stack);
  res.status(500).json({ message: "Server Error" });
});

// Start server
const PORT = process.env.PORT || 8000;
app.listen(PORT, () => {
  console.log(`✅ Server running at http://localhost:${PORT}`);
});

// --- Safety handlers ---
process.on("unhandledRejection", (reason, promise) => {
  console.error("⚠️ Unhandled Rejection:", reason);
});

process.on("uncaughtException", (err) => {
  console.error("💥 Uncaught Exception:", err);
  process.exit(1);
});
