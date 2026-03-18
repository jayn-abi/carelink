const mongoose = require('mongoose');

const donationSchema = new mongoose.Schema({
  needId: { type: mongoose.Schema.Types.ObjectId, ref: 'Need', required: true },
  orphanageName: { type: String, required: true },   // ✅ only name
  donationType: { type: String, enum: ['Cash', 'In-Kind'], required: true },
  amount: { type: Number, default: 0 },
  donorName: { type: String },
  donorEmail: { type: String },
  donorPhone: { type: String },
  receiptUrl: { type: String }, // uploaded receipt
  paymentType: { type: String }, // "gcash" | "bank"
  isRecurring: { type: Boolean, default: false },
  status: { type: String, enum: ['pending', 'verified'], default: 'pending' },
  createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model('Donation', donationSchema);
