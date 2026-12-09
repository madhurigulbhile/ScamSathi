const mongoose = require("mongoose");

const CATEGORIES = [
  "bank_kyc",
  "lottery_prize",
  "job_scam",
  "investment",
  "loan_app",
  "delivery_courier",
  "impersonation",
  "other",
];

const reportSchema = new mongoose.Schema(
  {
    type: { type: String, enum: ["phone", "upi", "link"], required: true },
    value: { type: String, required: true },
    category: { type: String, enum: CATEGORIES, default: "other" },
    note: { type: String, maxlength: 300, default: "" },
    reporterKey: { type: String, required: true },
  },
  { timestamps: true }
);

// One report per reporter per value (stops one person inflating the count)
reportSchema.index({ type: 1, value: 1, reporterKey: 1 }, { unique: true });

module.exports = mongoose.model("Report", reportSchema);
module.exports.CATEGORIES = CATEGORIES;