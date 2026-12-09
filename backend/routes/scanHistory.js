const express = require("express");
const mongoose = require("mongoose");
const ScanHistory = require("../models/ScanHistory");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();
const SCAN_TYPES = ScanHistory.SCAN_TYPES;

function cleanLinks(value) {
  if (!Array.isArray(value)) return [];
  return value
    .map((item) => String(item).trim().slice(0, 2000))
    .filter(Boolean)
    .slice(0, 20);
}

// Save a scan (link, message, screenshot or qr) for the logged-in user
router.post("/scan-history", authMiddleware, async (req, res) => {
  try {
    const body = req.body || {};

    if (!SCAN_TYPES.includes(body.scanType)) {
      return res.status(400).json({
        message: `scanType must be one of: ${SCAN_TYPES.join(", ")}.`,
      });
    }

    const inputText = String(body.inputText ?? "").trim().slice(0, 10000);

    if (!inputText) {
      return res.status(400).json({
        message: "Scanned text or URL is required.",
      });
    }

    let score = null;
    if (body.score !== null && body.score !== undefined) {
      const parsed = Number(body.score);
      if (Number.isFinite(parsed)) {
        score = Math.max(0, Math.min(100, Math.round(parsed)));
      }
    }

    const when = new Date(body.clientTimestamp);
    const clientTimestamp = Number.isNaN(when.getTime()) ? new Date() : when;

    const scan = await ScanHistory.create({
      userId: req.user.id,
      scanType: body.scanType,
      inputText,
      status: String(body.status || "unknown").trim().slice(0, 50),
      score,
      summary: String(body.summary || "").slice(0, 2000),
      links: cleanLinks(body.links),
      clientTimestamp,
    });

    return res.status(201).json({
      message: "Scan saved successfully.",
      scan,
    });
  } catch (error) {
    console.error("Saving scan failed:", error.message);
    return res.status(500).json({
      message: "Could not save scan history.",
    });
  }
});

// Get only the logged-in user's scans (newest first)
router.get("/scan-history", authMiddleware, async (req, res) => {
  try {
    const scans = await ScanHistory.find({ userId: req.user.id })
      .sort({ clientTimestamp: -1, createdAt: -1 })
      .limit(200)
      .lean();

    return res.json({ scans });
  } catch (error) {
    console.error("Loading scan history failed:", error.message);
    return res.status(500).json({
      message: "Could not load scan history.",
    });
  }
});

// Delete ALL scans of the logged-in user
// (must be defined before the "/:id" route)
router.delete("/scan-history", authMiddleware, async (req, res) => {
  try {
    const result = await ScanHistory.deleteMany({ userId: req.user.id });

    return res.json({
      message: "Scan history cleared.",
      deleted: result.deletedCount,
    });
  } catch (error) {
    console.error("Clearing scan history failed:", error.message);
    return res.status(500).json({
      message: "Could not clear scan history.",
    });
  }
});

// Delete one scan only if it belongs to the logged-in user
router.delete("/scan-history/:id", authMiddleware, async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({
        message: "Invalid scan ID.",
      });
    }

    const deletedScan = await ScanHistory.findOneAndDelete({
      _id: req.params.id,
      userId: req.user.id,
    });

    if (!deletedScan) {
      return res.status(404).json({
        message: "Scan not found.",
      });
    }

    return res.json({
      message: "Scan deleted successfully.",
    });
  } catch (error) {
    console.error("Deleting scan failed:", error.message);
    return res.status(500).json({
      message: "Could not delete scan.",
    });
  }
});

module.exports = router;