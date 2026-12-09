const mongoose = require("mongoose");

const SCAN_TYPES = ["link", "message", "screenshot", "qr"];

const scanHistorySchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },

    // link = link checker, message = AI message checker,
    // screenshot = screenshot scanner, qr = QR scanner
    scanType: {
      type: String,
      enum: SCAN_TYPES,
      required: true,
    },

    // The URL, the message text, the text read from a screenshot,
    // or the QR content (link / UPI id / plain text).
    inputText: {
      type: String,
      required: true,
      trim: true,
    },

    // high / medium / low / listed / not_found / upi / text / unknown ...
    status: {
      type: String,
      default: "unknown",
      trim: true,
    },

    score: {
      type: Number,
      min: 0,
      max: 100,
      default: null,
    },

    // Short result summary shown in the history list.
    summary: {
      type: String,
      default: "",
    },

    // Links found inside a message or screenshot.
    links: {
      type: [String],
      default: [],
    },

    // When the scan happened on the phone.
    clientTimestamp: {
      type: Date,
      default: Date.now,
    },
  },
  {
    timestamps: true,
  }
);

scanHistorySchema.index({ userId: 1, createdAt: -1 });

module.exports = mongoose.model("ScanHistory", scanHistorySchema);
module.exports.SCAN_TYPES = SCAN_TYPES;