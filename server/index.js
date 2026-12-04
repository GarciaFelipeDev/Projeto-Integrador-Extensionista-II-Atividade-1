import "dotenv/config";
import express from "express";
import db from "./db.js";
import auth, { autenticar } from "./auth.js";
import doadores from "./routes/doadores.js";
import itens from "./routes/itens.js";
import doacoes from "./routes/doacoes.js";

if (!process.env.JWT_SECRET) {
  console.error("Defina JWT_SECRET no arquivo .env");
  process.exit(1);
}

const app = express();
const port = Number(process.env.PORT) || 3333;
const appName = process.env.APP_NAME || "ConectaDoa";

app.use(express.json());

// Rotas públicas
app.get("/api/health", async (_req, res) => {
  try {
    await db.execute("SELECT 1");
    res.json({
      status: "ok",
      banco: "ok",
      service: appName,
      timestamp: new Date().toISOString(),
    });
  } catch {
    res.status(500).json({
      status: "ok",
      banco: "erro",
      service: appName,
      timestamp: new Date().toISOString(),
    });
  }
});
app.use("/api/auth", auth);

// Daqui para baixo, toda rota exige token JWT válido
app.use("/api", autenticar);
app.use("/api/doadores", doadores);
app.use("/api/itens", itens);
app.use("/api/doacoes", doacoes);

// Tratador de erros: qualquer erro não tratado vira 500
app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ erro: "Erro interno do servidor" });
});

app.listen(port, (error) => {
  if (error) {
    console.error(`Erro ao iniciar API na porta ${port}:`, error.message);
    process.exit(1);
  }

  console.log(`API ${appName} rodando em http://localhost:${port}`);
});
