import "dotenv/config";
import { defineConfig } from "drizzle-kit";

/**
 * Lee la base desde DATABASE_URL, igual que la aplicación.
 *
 * Así un mismo comando sirve para la base local y para la de la nube:
 *
 *   npx drizzle-kit push                       # usa el .env
 *   DATABASE_URL="postgresql://..." npx drizzle-kit push   # o directo
 *
 * Sin DATABASE_URL no se ejecuta a propósito, para que nunca se creen
 * las tablas en una base equivocada por accidente.
 */
const url = process.env.DATABASE_URL?.trim();

if (!url) {
  console.error("");
  console.error("  Falta DATABASE_URL: no sé a qué base hay que subir las tablas.");
  console.error("");
  console.error("  Opciones:");
  console.error("    · Crear un archivo .env con:");
  console.error("        DATABASE_URL=postgresql://usuario:clave@host:5432/app_db");
  console.error("    · O pasarla al comando:");
  console.error('        DATABASE_URL="postgresql://..." npx drizzle-kit push');
  console.error("");
  process.exit(1);
}

export default defineConfig({
  schema: "./src/db/schema.ts",
  dialect: "postgresql",
  out: "./drizzle",
  dbCredentials: { url },
  strict: true,
  verbose: true,
});
