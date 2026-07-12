const pool = require('../config/db');

exports.getAllDepartments = async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM department ORDER BY id');
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.createDepartment = async (req, res) => {
  try {
    const { name, code, head, parent_department_id, employee_count, status } = req.body;
    const result = await pool.query(
      `INSERT INTO department (name, code, head, parent_department_id, employee_count, status)
       VALUES ($1,$2,$3,$4,$5,$6) RETURNING *`,
      [name, code, head, parent_department_id || null, employee_count || 0, status || 'Active']
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};