# 📦 SQL-EXCEL-CONNECT

Proyecto backend con **Node.js + PostgreSQL + MongoDB** que permite importar datos desde Excel y gestionar registros con logs de eliminación.

---

## 🗂️ Estructura del proyecto
```
SQL-EXCEL-CONNECT/
├── src/
│   ├── config/
│   │   ├── db.js                          ← Conexión PostgreSQL
│   │   └── mongodb.js                     ← Conexión MongoDB
│   ├── controllers/
│   │   ├── students.controller.js         ← CRUD students + log MongoDB
│   │   └── importExcel.controller.js      ← Importar Excel a PostgreSQL
│   ├── models/
│   │   ├── students.model.js              ← Queries PostgreSQL students
│   │   ├── importExcel.model.js           ← Queries PostgreSQL import
│   │   └── deletedRecord.model.mongo.js   ← Schema MongoDB logs
│   ├── routes/
│   │   ├── students.routes.js             ← Rutas CRUD students
│   │   └── import.routes.js               ← Ruta importar Excel
│   ├── data/
│   │   └── data.xlsx                      ← Archivo Excel con los datos
│   └── app.js                             ← Entrada principal del servidor
├── .env                                   ← Variables de entorno (no subir a git)
├── .gitignore                             ← Archivos ignorados por git
└── package.json                           ← Dependencias y scripts
```

---

## 🔁 Flujo para inicializar un proyecto desde cero

Sigue este orden siempre que arranques un proyecto nuevo de Node.js:
```
1. Crear carpeta del proyecto
        ↓
2. npm init -y
        ↓
3. Instalar dependencias
        ↓
4. Crear .gitignore  →  agregar node_modules y .env
        ↓
5. Crear .env  →  agregar variables de entorno
        ↓
6. Crear estructura de carpetas (src, config, models, controllers, routes)
        ↓
7. Configurar app.js
        ↓
8. npm start
```

---

## ⚙️ Requisitos previos

| Herramienta | Versión recomendada | Verificar con |
|---|---|---|
| Node.js | 18 o superior | `node --version` |
| npm | viene con Node | `npm --version` |
| MongoDB | 8.2 o superior | `mongod --version` |

---

## 🚀 Instalación paso a paso

**1. Clonar el repositorio:**
```bash
git clone https://github.com/Alexis-pr/Sql-Excel-Conect.git
cd Sql-Excel-Conect
```

**2. Instalar todas las dependencias:**
```bash
npm install
```
Esto lee el `package.json` y descarga todo en `node_modules` automáticamente.

**3. Si quisieras instalar las dependencias manualmente una por una:**
```bash
npm install express        # servidor HTTP
npm install pg             # conexión PostgreSQL
npm install mongoose       # conexión MongoDB
npm install xlsx           # lectura de archivos Excel
npm install dotenv         # variables de entorno
```

**4. Para desarrollo con reinicio automático:**
```bash
npm install -D nodemon
```
Y en `package.json` agregar en scripts:
```json
"dev": "nodemon src/app.js"
```
Luego correr con `npm run dev` en vez de `npm start`.

---

## 🔐 Variables de entorno (.env)

Las credenciales **nunca deben estar hardcodeadas** en el código. Se guardan en un archivo `.env` en la raíz del proyecto.

**Crear el archivo `.env`:**
```env
# PostgreSQL
PG_USER=riwi_cohorte_6
PG_PASSWORD=Riwi2026+
PG_HOST=51.222.142.204
PG_DATABASE=richie_ft_tesla
PG_PORT=5432
PG_SCHEMA=m4s2_ypr

# MongoDB
MONGO_URI=mongodb://localhost:27017/sql_excel_logs

# Servidor
PORT=3000
```

**Actualizar `src/config/db.js` para usar el `.env`:**
```javascript
import pkg from "pg";
import dotenv from "dotenv";

dotenv.config();
const { Pool } = pkg;

export const pool = new Pool({
  user:     process.env.PG_USER,
  password: process.env.PG_PASSWORD,
  host:     process.env.PG_HOST,
  database: process.env.PG_DATABASE,
  options:  `-c search_path="${process.env.PG_SCHEMA}"`,
  port:     process.env.PG_PORT
});

pool.connect()
  .then(() => console.log("✅ Conectado a PostgreSQL"))
  .catch((err) => console.error("❌ Error PostgreSQL:", err.message));
```

**Actualizar `src/config/mongodb.js` para usar el `.env`:**
```javascript
import mongoose from "mongoose";
import dotenv from "dotenv";

dotenv.config();

const connectMongoDB = async () => {
  try {
    await mongoose.connect(process.env.MONGO_URI);
    console.log("✅ Conectado a MongoDB");
  } catch (error) {
    console.error("❌ Error MongoDB:", error.message);
  }
};

export default connectMongoDB;
```

---

## 🙈 .gitignore

Crear un archivo `.gitignore` en la raíz para que git no suba archivos sensibles:
```
node_modules/
.env
```

> ⚠️ NUNCA subas el `.env` a GitHub — tiene contraseñas y credenciales.

---

## 🍃 Iniciar MongoDB

Verificar que el servicio esté corriendo (PowerShell como administrador):
```powershell
Get-Service -Name MongoDB
```
Debe decir `Running`. Si dice `Stopped`:
```powershell
Start-Service -Name MongoDB
```

Entrar a la consola:
```bash
mongosh
use sql_excel_logs
db.deletedrecords.find().pretty()
```

---

## ▶️ Correr el proyecto
```bash
npm start
```

Debes ver:
```
✅ Conectado a MongoDB
✅ Conectado a PostgreSQL
Servidor corriendo en puerto 3000 🚀
```

---

## 📡 Endpoints disponibles

### Students
| Método | Ruta | Descripción |
|---|---|---|
| GET | `/api/students` | Todos los estudiantes |
| GET | `/api/students/:id` | Estudiante por ID |
| POST | `/api/students` | Crear estudiante |
| PUT | `/api/students/:id` | Actualizar estudiante |
| DELETE | `/api/students/:id` | Eliminar + log en MongoDB |

**Body para POST y PUT:**
```json
{
  "name": "Laura García",
  "email": "laura@mail.com",
  "phone": "3001234567"
}
```

### Importar Excel
| Método | Ruta | Descripción |
|---|---|---|
| POST | `/api/import-excel` | Importa `data.xlsx` a PostgreSQL |

> No requiere body. Lee el archivo desde `src/data/data.xlsx`.

---

## 📊 Flujo de importación Excel
```
POST /api/import-excel
        ↓
  Lee src/data/data.xlsx
        ↓
  Por cada fila:
    1. student    → obtiene id
    2. teacher    → obtiene id  (con caché)
    3. category   → obtiene id  (con caché)
    4. course     → usa ids de teacher y category  (con caché)
    5. sede       → obtiene id  (con caché)
    6. inscription → une todos los ids
        ↓
  Responde: { message, total }
```

---

## 🗑️ Flujo de eliminación con log MongoDB
```
DELETE /api/students/:id
        ↓
  Busca el registro en PostgreSQL
        ↓
  Guarda copia en MongoDB  ← log con fecha de eliminación
        ↓
  Elimina de PostgreSQL
        ↓
  Responde confirmación
```

**Estructura del log en MongoDB:**
```json
{
  "_id": "ObjectId de MongoDB",
  "tabla": "students",
  "data": {
    "id": 51,
    "name": "Andres Lopez",
    "email": "andres.lopez26@mail.com",
    "phone": "3260996058",
    "created_at": "2026-03-02T06:21:41.782Z"
  },
  "deletedAt": "2026-03-02T16:42:45.997Z"
}
```

---

## ⚠️ Problemas comunes y soluciones

| Error | Causa | Solución |
|---|---|---|
| `Cannot find module` | Ruta del import incorrecta | Verifica que use `../` correcto |
| POST Excel se queda pensando | MongoDB o PostgreSQL sin conexión | Verifica que ambos servicios estén activos |
| `mongosh` no se reconoce | No está en el PATH | Agrega `C:\Program Files\MongoDB\Server\8.2\bin` al PATH |
| `does not provide an export named` | Modelo desactualizado | Reemplaza el modelo con la versión correcta |
| MongoDB `Stopped` | Servicio apagado | `Start-Service -Name MongoDB` en PowerShell admin |
| `.env` no funciona | `dotenv.config()` no se llama | Agrégalo al inicio de cada archivo de config |

---

## 📝 Notas finales

- **PostgreSQL** → datos activos del negocio
- **MongoDB** → historial de eliminados para recuperación
- El patrón de log se replica para otras tablas siguiendo la misma lógica de `students.controller.js`
- Siempre usar `.env` para credenciales — nunca hardcodear contraseñas en el código