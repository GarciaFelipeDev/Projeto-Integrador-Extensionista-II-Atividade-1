import "dotenv/config";
import express from "express";

const app = express();
const port = Number(process.env.PORT) || 3001;
const appName = process.env.APP_NAME || "ConectaDoa";

app.use(express.json());

app.get("/api/health", (_req, res) => {
  res.json({
    status: "ok",
    service: appName,
    timestamp: new Date().toISOString(),
  });
});

app.listen(port, () => {
  console.log(`API ${appName} rodando em http://localhost:${port}`);
});
