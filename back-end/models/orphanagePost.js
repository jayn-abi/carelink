const mongoose = require("mongoose");

const orphanagePostSchema = new mongoose.Schema({
  title: { type: String, required: true },
  content: { type: String, required: true },
  imageUrl: { type: String },
  orphanageName: { type: String, required: true },
  likes: { type: Number, default: 0 },
  comments: [
    {
      text: { type: String },
      createdAt: { type: Date, default: Date.now }
    }
  ]
}, { timestamps: true });

// ✅ Ensure comments is always an array
orphanagePostSchema.path("comments").default(() => []);

module.exports = mongoose.model("OrphanagePost", orphanagePostSchema);
