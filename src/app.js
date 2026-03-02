  import express from "express";
  import connectMongoDB from "./config/mongodb.js";

  import studentsRoutes from "./routes/students.routes.js";
  import importRoutes from "./routes/import.routes.js";

  const app = express();

  app.use(express.json());
  connectMongoDB();
  // 👇 registras cada módulo manualmente
  app.use("/api/students", studentsRoutes);
  app.use("/api/import-excel", importRoutes);

  app.listen(3000, () =>
    console.log("Servidor corriendo en puerto 3000 🚀")
  );

