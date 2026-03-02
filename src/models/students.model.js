import { pool } from "../config/db.js";

export const createStudentDB = (name, email, phone) =>
  pool.query(
    `INSERT INTO students(name,email,phone,created_at)
     VALUES($1,$2,$3,NOW())
     RETURNING *`,
    [name, email, phone]
  );

export const getStudentsDB = () =>
  pool.query("SELECT * FROM students ORDER BY id");

export const getStudentByIdDB = (id) =>
  pool.query("SELECT * FROM students WHERE id=$1", [id]);

export const updateStudentDB = (id, name, email, phone) =>
  pool.query(
    `UPDATE students
     SET name=$1, email=$2, phone=$3
     WHERE id=$4
     RETURNING *`,
    [name, email, phone, id]
  );

export const deleteStudentDB = (id) =>
  pool.query(
    "DELETE FROM students WHERE id=$1 RETURNING *",
    [id]
  );