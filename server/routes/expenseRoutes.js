const express = require('express');
const router = express.Router();
const { addExpense, getExpenses, getInsights } = require('../controllers/expenseController');

router.post('/expenses', addExpense);
router.get('/expenses', getExpenses);
router.get('/insights', getInsights);

module.exports = router;
