const express = require('express');
const router = express.Router();
const { getAllDepartments, createDepartment } = require('../controllers/departmentController');

router.get('/', getAllDepartments);
router.post('/', createDepartment);

module.exports = router;