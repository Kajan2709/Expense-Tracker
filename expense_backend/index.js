
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

const Expense = require('./models/Expense');

app.get('/expenses', async (req, res) => {
  try {
    const expenses = await Expense.find()
      .sort({ date: -1 });

    res.json(expenses);
  } catch (error) {
    res.status(500).json({
      message: 'Failed to fetch expenses'
    });
  }
});

app.post('/expenses', async (req, res) => {
  try {
    const { title, amount, category } = req.body;

    if (
      typeof title !== 'string' ||
      !title.trim() ||
      typeof amount !== 'number' ||
      !Number.isFinite(amount) ||
      amount <= 0
    ) {
      return res.status(400).json({
        message: 'Valid title and amount are required'
      });
    }

    const expense = await Expense.create({
      title: title.trim(),
      amount,
      category: category || 'Other'
    });

    res.status(201).json(expense);
  } catch (error) {
    res.status(400).json({
      message: 'Invalid expense data'
    });
  }
});

app.delete('/expenses/:id', async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({
        message: 'Invalid expense ID'
      });
    }

    const deleted = await Expense.findByIdAndDelete(
      req.params.id
    );

    if (!deleted) {
      return res.status(404).json({
        message: 'Expense not found'
      });
    }

    res.json({ message: 'Expense deleted' });
  } catch (error) {
    res.status(500).json({
      message: 'Unable to delete expense'
    });
  }
});

app.put('/expenses/:id', async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({
        message: 'Invalid expense ID'
      });
    }

    const { title, amount, category } = req.body;

    if (
      typeof title !== 'string' ||
      !title.trim() ||
      typeof amount !== 'number' ||
      !Number.isFinite(amount) ||
      amount <= 0
    ) {
      return res.status(400).json({
        message: 'Valid title and amount are required'
      });
    }

    const updated = await Expense.findByIdAndUpdate(
      req.params.id,
      { title: title.trim(), amount, category },
      { new: true, runValidators: true }
    );

    if (!updated) {
      return res.status(404).json({
        message: 'Expense not found'
      });
    }

    res.json(updated);
  } catch (error) {
    res.status(400).json({
      message: 'Invalid expense data'
    });
  }
});

async function start() {
  try {
    await mongoose.connect(
      process.env.MONGODB_URI ||
      'mongodb://127.0.0.1:27017/expenses'
    );

    app.listen(3000, '0.0.0.0', () => {
      console.log('API running on port 3000');
    });
  } catch (error) {
    console.error('Database connection failed', error);
    process.exit(1);
  }
}

start();
