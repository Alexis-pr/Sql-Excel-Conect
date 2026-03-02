import {
  createStudentDB,
  getStudentsDB,
  getStudentByIdDB,
  updateStudentDB,
  deleteStudentDB
} from "../models/students.model.js";


import DeletedRecord from "../models/deletedRecord.model.mongo.js";  // activa la funcion de modelo


export const createStudent = async (req, res) => {
  try {
    const { name, email, phone } = req.body;

    if (!name || !email)
      return res.status(400).json({ message: "name y email obligatorios" });

    const result = await createStudentDB(name, email, phone);

    res.status(201).json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const getStudents = async (req, res) => {
  const result = await getStudentsDB();
  res.json(result.rows);
};

export const getStudentById = async (req, res) => {
  const result = await getStudentByIdDB(req.params.id);
  res.json(result.rows[0]);
};

export const updateStudent = async (req, res) => {
  const { name, email, phone } = req.body;

  const result = await updateStudentDB(
    req.params.id,
    name,
    email,
    phone
  );

  res.json(result.rows[0]);
};


export const deleteStudent = async (req, res) => {
  try {
    // 1. Busca el student antes de eliminarlo
    const found = await getStudentByIdDB(req.params.id); 

    if (!found.rows[0])
      return res.status(404).json({ message: "Estudiante no encontrado" });

    // 2. Guarda en MongoDB como log
    await DeletedRecord.create({
      tabla: "students",  // se modifica dependiendo de la tabla que se vaya a traer
      data: found.rows[0]
    });

    // 3. Elimina de PostgreSQL
    const result = await deleteStudentDB(req.params.id);
    res.json({ message: "Estudiante eliminado y log guardado ✅", data: result.rows[0] });

  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};