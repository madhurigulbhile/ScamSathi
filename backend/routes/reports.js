const express = require("express");
const jwt = require("jsonwebtoken");
const Report = require("../models/Report");

const router = express.Router();
const CATEGORIES = Report.CATEGORIES;

// ---------- normalizers: same scam value must always map to the same string ----------
function normalizePhone(raw) {
  let digits = String(raw || "").replace(/\D/g, "");
  if (digits.length > 10 && (digits.startsWith("91") || digits.startsWith("0"))) {
    digits = digits.slice(-10);
  }
  return /^[6-9]\d{9}$/.test(digits) ? digits : null;
}

function normalizeUpi(raw) {
  const v = String(raw || "").trim().toLowerCase();
  return /^[a-z0-9._-]{2,256}@[a-z][a-z0-9]{1,64}$/.test(v) ? v : null;
}

function normalizeLink(raw) {
  let v = String(raw || "").trim();
  if (!v) return null;
  if (!/^https?:\/\//i.test(v)) v = "https://" + v;
  try {
    const u = new URL(v);
    if (!u.hostname.includes(".")) return null;
    const host = u.hostname.toLowerCase().replace(/^www\./, "");
    const path = u.pathname.replace(/\/+$/, "");
    return host + path; // query string dropped on purpose
  } catch {
    return null;
  }
}

const normalizers = { phone: normalizePhone, upi: normalizeUpi, link: normalizeLink };

function normalize(type, value) {
  const fn = normalizers[type];
  return fn ? fn(value) : null;
}

// ---------- who is reporting: logged-in user if token is valid, else IP ----------
function getReporterKey(req) {
  const header = req.headers.authorization || "";
  if (header.startsWith("Bearer ")) {
    try {
      const payload = jwt.verify(header.slice(7), process.env.JWT_SECRET);
      const id = payload.id || payload._id || payload.userId;
      if (id) return `user:${id}`;
    } catch (_) {}
  }
  return `ip:${req.ip}`;
}

// POST /api/reports  { type, value, category, note }
router.post("/", async (req, res) => {
  try {
    const { type, value, category, note } = req.body || {};
    const normalized = normalize(type, value);

    if (!normalized) {
      return res
        .status(400)
        .json({ error: "Please enter a valid value.", code: "invalid_value" });
    }

    await Report.create({
      type,
      value: normalized,
      category: CATEGORIES.includes(category) ? category : "other",
      note: String(note || "").trim().slice(0, 300),
      reporterKey: getReporterKey(req),
    });

    res.status(201).json({ message: "Report submitted." });
  } catch (error) {
    if (error.code === 11000) {
      return res
        .status(409)
        .json({ error: "You already reported this.", code: "already_reported" });
    }
    console.error("Report submit failed:", error.message);
    res.status(500).json({ error: "Could not submit report.", code: "server_error" });
  }
});

// GET /api/reports/check?type=phone&value=9876543210
router.get("/check", async (req, res) => {
  try {
    const { type, value } = req.query;
    const normalized = normalize(type, value);

    if (!normalized) {
      return res
        .status(400)
        .json({ error: "Please enter a valid value.", code: "invalid_value" });
    }

    const groups = await Report.aggregate([
      { $match: { type, value: normalized } },
      {
        $group: {
          _id: "$category",
          count: { $sum: 1 },
          last: { $max: "$createdAt" },
        },
      },
    ]);

    const categories = {};
    let total = 0;
    let lastReportedAt = null;

    for (const g of groups) {
      categories[g._id] = g.count;
      total += g.count;
      if (!lastReportedAt || g.last > lastReportedAt) lastReportedAt = g.last;
    }

    // Notes and reporter info are deliberately NOT returned (privacy)
    res.json({ type, value: normalized, total, categories, lastReportedAt });
  } catch (error) {
    console.error("Report check failed:", error.message);
    res.status(500).json({ error: "Could not check this value.", code: "server_error" });
  }
});

module.exports = router;