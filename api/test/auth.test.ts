import request from "supertest";
import { buildApp, TOKEN_ANA } from "./helpers";

describe("autenticación JWT", () => {
  const { app } = buildApp();

  it("/health es público", async () => {
    const res = await request(app).get("/health");
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ status: "ok" });
  });

  it.each([["/accounts"], ["/accounts/1000001111/movements"]])(
    "%s sin token responde 401",
    async (path) => {
      const res = await request(app).get(path);
      expect(res.status).toBe(401);
      expect(res.body.error.reason).toBe("missing_token");
    },
  );

  it("POST /transfers sin token responde 401", async () => {
    const res = await request(app).post("/transfers").send({});
    expect(res.status).toBe(401);
  });

  it("token inválido responde 401 sin detalles", async () => {
    const res = await request(app).get("/accounts").set("Authorization", "Bearer basura");
    expect(res.status).toBe(401);
    expect(res.body.error.reason).toBe("invalid_token");
  });

  it("esquema distinto de Bearer responde 401", async () => {
    const res = await request(app).get("/accounts").set("Authorization", `Basic ${TOKEN_ANA}`);
    expect(res.status).toBe(401);
  });

  it("token válido permite el acceso", async () => {
    const res = await request(app).get("/accounts").set("Authorization", `Bearer ${TOKEN_ANA}`);
    expect(res.status).toBe(200);
  });
});
