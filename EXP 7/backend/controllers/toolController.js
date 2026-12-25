const Tool = require('../models/Tool');
const { seedDefaultTools } = require('../config/db');

// GET /api/tools?search=...&category=...&available=...
const getTools = async (req, res) => {
  try {
    const { search, category, available } = req.query;
    const filter = {};

    if (category && category !== 'All') {
      filter.category = category;
    }
    if (available === 'true') {
      filter.isAvailable = true;
    } else if (available === 'false') {
      filter.isAvailable = false;
    }
    if (search && search.trim()) {
      const regex = new RegExp(search.trim(), 'i');
      filter.$or = [
        { name: regex },
        { category: regex },
        { location: regex },
        { description: regex },
      ];
    }

    const tools = await Tool.find(filter).sort({ createdAt: -1 });
    return res.status(200).json({ success: true, data: tools });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

// GET /api/tools/:id
const getToolById = async (req, res) => {
  try {
    const tool = await Tool.findById(req.params.id);
    if (!tool) {
      return res.status(404).json({ success: false, message: 'Tool not found.' });
    }
    return res.status(200).json({ success: true, data: tool });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

// POST /api/tools
const createTool = async (req, res) => {
  try {
    const tool = await Tool.create(req.body);
    return res.status(201).json({
      success: true,
      message: 'Tool listed successfully.',
      data: tool,
    });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
};

// PUT /api/tools/:id
const updateTool = async (req, res) => {
  try {
    const tool = await Tool.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });
    if (!tool) {
      return res.status(404).json({ success: false, message: 'Tool not found.' });
    }
    return res.status(200).json({
      success: true,
      message: 'Tool updated successfully.',
      data: tool,
    });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
};

// DELETE /api/tools/:id
const deleteTool = async (req, res) => {
  try {
    const tool = await Tool.findByIdAndDelete(req.params.id);
    if (!tool) {
      return res.status(404).json({ success: false, message: 'Tool not found.' });
    }
    return res.status(200).json({
      success: true,
      message: 'Tool deleted successfully.',
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

// POST /api/tools/seed
const seedTools = async (_req, res) => {
  try {
    await seedDefaultTools();
    const tools = await Tool.find().sort({ createdAt: -1 });
    return res.status(200).json({
      success: true,
      message: 'Tools collection ready.',
      data: tools,
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

module.exports = {
  getTools,
  getToolById,
  createTool,
  updateTool,
  deleteTool,
  seedTools,
};
