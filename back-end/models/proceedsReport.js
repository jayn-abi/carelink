// const mongoose = require('mongoose');

// const breakdownSchema = new mongoose.Schema({
//   label: { type: String, required: true }, // e.g. "Food"
//   amount: { type: Number, default: 0 },
//   max: { type: Number, default: 0 },       // max for progress bar scaling
// }, { _id: false });

// const impactSchema = new mongoose.Schema({
//   title: { type: String, required: true }, // e.g. "School Supplies"
//   desc: { type: String, required: true },  // e.g. "Provided materials for 500 kids"
// }, { _id: false });

// const proceedsReportSchema = new mongoose.Schema({
//   month: { type: Date, required: true }, // start of the month
//   orphanageId: { type: mongoose.Schema.Types.ObjectId, ref: 'Orphanage', default: null },
  
//   monthlySummary: {
//     totalDonations: { type: Number, default: 0 },
//     donorCount: { type: Number, default: 0 },
//     needsFulfilled: { type: Number, default: 0 },
//     needsTotal: { type: Number, default: 0 },
//     inKindItemsCount: { type: Number, default: 0 },
//   },

//   donationBreakdown: [breakdownSchema],
//   impacts: [impactSchema],

//   createdAt: { type: Date, default: Date.now }
// });

// // Optional: ensure one report per month/orphanage
// proceedsReportSchema.index({ month: 1, orphanageId: 1 }, { unique: true });

// module.exports = mongoose.model('ProceedsReport', proceedsReportSchema);
