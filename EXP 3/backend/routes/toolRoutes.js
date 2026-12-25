const express = require('express');
const router = express.Router();
const {
  getTools,
  getToolById,
  createTool,
  updateTool,
  deleteTool,
  seedTools,
} = require('../controllers/toolController');

router.get('/', getTools);
router.post('/seed', seedTools);
router.get('/:id', getToolById);
router.post('/', createTool);
router.put('/:id', updateTool);
router.delete('/:id', deleteTool);

module.exports = router;
