const Expense = require('../models/Expense');

// @desc    Add a new expense
// @route   POST /expenses
// @access  Public
const addExpense = async (req, res) => {
  try {
    const { amount, category, note, date } = req.body;

    if (!amount || !category || !date) {
      return res.status(400).json({ message: 'Please provide amount, category and date' });
    }

    const expense = await Expense.create({
      amount,
      category,
      note,
      date,
    });

    res.status(201).json(expense);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @desc    Fetch all expenses
// @route   GET /expenses
// @access  Public
const getExpenses = async (req, res) => {
  try {
    const expenses = await Expense.find({}).sort({ date: -1 });
    res.status(200).json(expenses);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @desc    Generate spending insights
// @route   GET /insights
// @access  Public
const getInsights = async (req, res) => {
  try {
    const now = new Date();
    // Start of current week (assuming last 7 days vs previous 7 days)
    const oneWeekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
    const twoWeeksAgo = new Date(now.getTime() - 14 * 24 * 60 * 60 * 1000);

    const expensesThisWeek = await Expense.find({
      date: { $gte: oneWeekAgo, $lte: now }
    });

    const expensesLastWeek = await Expense.find({
      date: { $gte: twoWeeksAgo, $lt: oneWeekAgo }
    });

    const calculateTotal = (expenses) => {
      return expenses.reduce((acc, curr) => acc + curr.amount, 0);
    };

    const getCategoryBreakdown = (expenses) => {
      return expenses.reduce((breakdown, expense) => {
        if (!breakdown[expense.category]) {
          breakdown[expense.category] = 0;
        }
        breakdown[expense.category] += expense.amount;
        return breakdown;
      }, {});
    };

    const totalThisWeek = calculateTotal(expensesThisWeek);
    const breakdownThisWeek = getCategoryBreakdown(expensesThisWeek);
    
    const totalLastWeek = calculateTotal(expensesLastWeek);
    const breakdownLastWeek = getCategoryBreakdown(expensesLastWeek);

    // Generate insight messages
    let messages = [];

    if (totalLastWeek === 0) {
      messages.push("No data from last week to compare.");
    }

    let highestCategory = null;
    let highestAmount = 0;

    for (const category in breakdownThisWeek) {
      if (breakdownThisWeek[category] > highestAmount) {
        highestAmount = breakdownThisWeek[category];
        highestCategory = category;
      }

      const spentThis = breakdownThisWeek[category];
      const spentLast = breakdownLastWeek[category] || 0;

      if (spentLast > 0) {
        const diff = spentThis - spentLast;
        const percentage = Math.round((Math.abs(diff) / spentLast) * 100);
        
        if (diff > 0) {
          messages.push(`You spent ${percentage}% more on ${category} this week.`);
        } else if (diff < 0) {
          messages.push(`You reduced spending on ${category} by ${percentage}%.`);
        }
      }
    }

    if (highestCategory) {
      messages.push(`Your highest spending category is ${highestCategory}.`);
    }

    res.status(200).json({
      totalSpendingThisWeek: totalThisWeek,
      categoryBreakdown: breakdownThisWeek,
      insights: messages
    });

  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = {
  addExpense,
  getExpenses,
  getInsights,
};
